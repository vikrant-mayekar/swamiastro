<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AskedQuestion;
use App\Models\Astrologer;
use App\Models\AstrologerPayout;
use App\Models\BlogPost;
use App\Models\Booking;
use App\Models\Consultation;
use App\Models\MallItem;
use App\Models\MallOrder;
use App\Models\Permission;
use App\Models\Role;
use App\Models\SupportTicket;
use App\Models\User;
use App\Models\UserNotification;
use App\Models\WalletTransaction;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class AdminPortalController extends Controller
{
    private function guard(Request $request, string ...$anyPermission): void
    {
        $user = $request->user();
        if (!$user || $user->is_suspended) {
            abort(403, 'Account suspended or unauthenticated.');
        }

        foreach ($anyPermission as $perm) {
            if ($user->hasPermission($perm)) {
                return;
            }
        }

        $needed = implode(' or ', $anyPermission);
        abort(403, "Forbidden: missing required permission ($needed).");
    }

    public function overview(Request $request): JsonResponse
    {
        $this->guard($request, 'admin.dashboard.view');

        $completedCons = Consultation::where('status', 'Completed')->get();
        $grossRevenue = (int) $completedCons->sum('cost');
        $commissionRevenue = 0;
        foreach ($completedCons->load('astrologer:id,commission_rate') as $con) {
            $rate = (int) ($con->astrologer?->commission_rate ?: 25);
            $commissionRevenue += (int) floor(((int) $con->cost * $rate) / 100);
        }

        $pendingPayouts = AstrologerPayout::where('status', 'Processing');

        return response()->json([
            'success' => true,
            'overview' => [
                'total_users' => User::where('role', 'customer')->count(),
                'total_astrologers' => Astrologer::count(),
                'approved_astrologers' => Astrologer::where('verification_status', 'approved')->count(),
                'pending_kyc' => Astrologer::whereIn('verification_status', ['submitted', 'under_review'])->count(),
                'online_astrologers' => Astrologer::where('online', true)->count(),
                'live_consultations' => Consultation::whereIn('call_state', ['ringing', 'connected'])->count(),
                'completed_consultations' => $completedCons->count(),
                'gross_revenue' => $grossRevenue,
                'platform_commission_revenue' => $commissionRevenue,
                'pending_payout_count' => $pendingPayouts->count(),
                'pending_payout_amount' => (int) $pendingPayouts->sum('net_amount'),
                'open_tickets' => SupportTicket::where('status', '!=', 'Resolved')->count(),
                'unanswered_questions' => AskedQuestion::where('status', '!=', 'Answered')->count(),
                'mall_orders_count' => MallOrder::count(),
            ],
        ]);
    }

    public function astrologers(Request $request): JsonResponse
    {
        $this->guard($request, 'astrologers.kyc.review', 'astrologers.manage');

        $status = $request->query('status', 'all');
        $search = trim((string) $request->query('q', ''));

        $query = Astrologer::with('user:id,name,phone,email,is_suspended')->latest('id');
        if ($status !== 'all') {
            if ($status === 'pending') {
                $query->whereIn('verification_status', ['submitted', 'under_review']);
            } else {
                $query->where('verification_status', $status);
            }
        }
        if ($search !== '') {
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                    ->orWhere('city', 'like', "%{$search}%")
                    ->orWhere('pan_number', 'like', "%{$search}%");
            });
        }

        return response()->json([
            'success' => true,
            'astrologers' => $query->get(),
        ]);
    }

    public function verifyAstrologer(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'astrologers.kyc.review');

        $data = $request->validate([
            'verification_status' => ['required', 'in:approved,rejected,under_review'],
            'verification_note' => ['nullable', 'string', 'max:500'],
        ]);

        $astro = Astrologer::findOrFail($id);
        $isApproved = $data['verification_status'] === 'approved';
        $note = $data['verification_note']
            ?? ($isApproved ? 'Approved by Swami Astro Admin Desk.' : 'Please update KYC documents and resubmit.');

        $astro->update([
            'verification_status' => $data['verification_status'],
            'verified' => $isApproved,
            'verification_note' => $note,
            'status_text' => $isApproved ? ($astro->online ? 'Online' : 'Offline') : 'Verification '.$data['verification_status'],
            'next_available' => $isApproved ? ($astro->online ? 'Available Now' : 'Back Soon') : 'Pending Verification',
            'online' => $isApproved ? $astro->online : false,
            'is_available' => $isApproved ? $astro->is_available : false,
        ]);

        return response()->json([
            'success' => true,
            'message' => "Astrologer verification set to {$data['verification_status']}.",
            'astrologer' => $astro->fresh('user:id,name,phone,email,is_suspended'),
        ]);
    }

    public function updateAstrologerSettings(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'astrologers.manage');

        $data = $request->validate([
            'commission_rate' => ['sometimes', 'integer', 'min:0', 'max:70'],
            'price_per_min' => ['sometimes', 'integer', 'min:5', 'max:500'],
            'call_rate_per_minute' => ['sometimes', 'integer', 'min:5', 'max:500'],
            'video_price_per_min' => ['sometimes', 'integer', 'min:5', 'max:500'],
            'is_celebrity' => ['sometimes', 'boolean'],
            'availability_state' => ['sometimes', 'in:online,offline,busy'],
        ]);

        $astro = Astrologer::findOrFail($id);
        if (isset($data['availability_state'])) {
            $state = $data['availability_state'];
            $data['online'] = $state !== 'offline';
            $data['is_available'] = $state === 'online';
            $data['status_text'] = ucfirst($state);
        }
        $astro->update($data);

        return response()->json([
            'success' => true,
            'message' => 'Astrologer settings updated.',
            'astrologer' => $astro->fresh('user:id,name,phone,email,is_suspended'),
        ]);
    }

    public function payouts(Request $request): JsonResponse
    {
        $this->guard($request, 'payouts.manage');

        $status = $request->query('status', 'all');
        $query = AstrologerPayout::with('astrologer:id,name,phone,bank_account_name,bank_ifsc')->latest('id');
        if ($status !== 'all') {
            $query->where('status', $status);
        }

        return response()->json([
            'success' => true,
            'payouts' => $query->get(),
        ]);
    }

    public function processPayout(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'payouts.manage');

        $data = $request->validate([
            'status' => ['required', 'in:Settled,Rejected'],
        ]);

        $payout = AstrologerPayout::findOrFail($id);
        $payout->update([
            'status' => $data['status'],
            'processed_at' => now(),
        ]);

        return response()->json([
            'success' => true,
            'message' => "Payout {$payout->payout_code} marked as {$data['status']}.",
            'payout' => $payout->fresh('astrologer:id,name,bank_account_name,bank_ifsc'),
        ]);
    }

    public function users(Request $request): JsonResponse
    {
        $this->guard($request, 'users.manage', 'roles.manage');

        $search = trim((string) $request->query('q', ''));
        $query = User::with(['rbacRoles:id,slug,name', 'permissionOverrides:id,slug,name'])->latest('id');

        if ($search !== '') {
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                    ->orWhere('phone', 'like', "%{$search}%")
                    ->orWhere('email', 'like', "%{$search}%");
            });
        }

        $users = $query->get()->map(function (User $u) {
            return [
                'id' => $u->id,
                'name' => $u->name,
                'phone' => $u->phone,
                'email' => $u->email,
                'role' => $u->role,
                'wallet_balance' => $u->wallet_balance,
                'is_suspended' => (bool) $u->is_suspended,
                'rbac_roles' => $u->rbacRoles->map(fn (Role $r) => ['id' => $r->id, 'slug' => $r->slug, 'name' => $r->name])->values(),
                'effective_permissions' => $u->effectivePermissions(),
                'overrides' => $u->permissionOverrides->map(fn (Permission $p) => [
                    'id' => $p->id,
                    'slug' => $p->slug,
                    'allowed' => (bool) $p->pivot->allowed,
                ])->values(),
            ];
        });

        return response()->json([
            'success' => true,
            'users' => $users,
        ]);
    }

    public function adjustUserWallet(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'users.manage');

        $data = $request->validate([
            'amount' => ['required', 'integer', 'min:1', 'max:100000'],
            'type' => ['required', 'in:credit,debit'],
            'reason' => ['nullable', 'string', 'max:200'],
        ]);

        $user = DB::transaction(function () use ($id, $data) {
            $locked = User::lockForUpdate()->findOrFail($id);
            $amt = (int) $data['amount'];

            if ($data['type'] === 'debit') {
                if ($locked->wallet_balance < $amt) {
                    abort(422, 'Insufficient user wallet balance for debit.');
                }
                $locked->decrement('wallet_balance', $amt);
            } else {
                $locked->increment('wallet_balance', $amt);
            }

            WalletTransaction::create([
                'txn_id' => 'ADM'.random_int(10000, 99999),
                'user_id' => $locked->id,
                'title' => $data['type'] === 'credit' ? 'Admin Wallet Credit' : 'Admin Wallet Adjustment',
                'subtitle' => $data['reason'] ?? 'Swami Astro Support Adjustment',
                'amount' => $amt,
                'bonus' => 0,
                'type' => $data['type'],
                'status' => 'Success',
                'method' => 'Admin Desk',
                'reason' => $data['reason'] ?? 'Admin adjustment',
            ]);

            return $locked->fresh();
        });

        return response()->json([
            'success' => true,
            'message' => "Wallet updated. New balance: ₹{$user->wallet_balance}.",
            'wallet_balance' => $user->wallet_balance,
        ]);
    }

    public function toggleUserSuspend(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'users.manage');

        $target = User::findOrFail($id);
        if ($target->id === $request->user()->id) {
            return response()->json(['success' => false, 'message' => 'Cannot suspend your own active session.'], 422);
        }

        $target->update(['is_suspended' => !$target->is_suspended]);

        return response()->json([
            'success' => true,
            'is_suspended' => (bool) $target->is_suspended,
            'message' => $target->is_suspended ? 'Account suspended.' : 'Account reactivated.',
        ]);
    }

    public function consultations(Request $request): JsonResponse
    {
        $this->guard($request, 'consultations.monitor');

        return response()->json([
            'success' => true,
            'consultations' => Consultation::with(['user:id,name,phone', 'astrologer:id,name'])
                ->latest('id')
                ->take(40)
                ->get(),
            'bookings' => Booking::with(['user:id,name', 'astrologer:id,name'])
                ->latest('id')
                ->take(25)
                ->get(),
            'orders' => MallOrder::with('user:id,name')
                ->latest('id')
                ->take(25)
                ->get(),
        ]);
    }

    public function forceEndConsultation(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'consultations.monitor');

        $con = Consultation::with('astrologer')->findOrFail($id);
        $con->update([
            'status' => 'Completed',
            'call_state' => 'ended',
            'end_reason' => 'admin_terminated',
            'ended_at' => now(),
        ]);

        if ($con->astrologer) {
            $con->astrologer->update([
                'availability_state' => $con->astrologer->online ? 'online' : 'offline',
                'is_available' => (bool) $con->astrologer->online,
                'status_text' => $con->astrologer->online ? 'Online' : 'Offline',
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => "Consultation #{$id} force-ended.",
            'consultation' => $con->fresh(['user:id,name', 'astrologer:id,name']),
        ]);
    }

    public function content(Request $request): JsonResponse
    {
        $this->guard($request, 'content.manage');

        return response()->json([
            'success' => true,
            'blogs' => BlogPost::latest('id')->get(),
            'mall_items' => MallItem::latest('id')->get(),
        ]);
    }

    public function storeBlog(Request $request): JsonResponse
    {
        $this->guard($request, 'content.manage');

        $data = $request->validate([
            'title' => ['required', 'string', 'max:200'],
            'excerpt' => ['required', 'string', 'max:350'],
            'author' => ['nullable', 'string', 'max:100'],
            'category' => ['required', 'string', 'max:50'],
            'body' => ['required', 'string'],
        ]);

        $blog = BlogPost::create([
            'title' => $data['title'],
            'excerpt' => $data['excerpt'],
            'author' => ($data['author'] ?? '') ?: $request->user()->name,
            'views' => 1,
            'read_mins' => 4,
            'category' => $data['category'],
            'published_label' => now()->format('d M Y'),
            'sections' => [
                ['heading' => 'Vedic Insight', 'body' => $data['body']],
            ],
        ]);

        return response()->json(['success' => true, 'blog' => $blog], 201);
    }

    public function deleteBlog(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'content.manage');
        BlogPost::findOrFail($id)->delete();

        return response()->json(['success' => true]);
    }

    public function storeMallItem(Request $request): JsonResponse
    {
        $this->guard($request, 'content.manage');

        $data = $request->validate([
            'title' => ['required', 'string', 'max:150'],
            'category' => ['required', 'string', 'max:30'],
            'subtitle' => ['required', 'string', 'max:250'],
            'price' => ['required', 'integer', 'min:1'],
            'original_price' => ['required', 'integer', 'min:1'],
            'duration_or_spec' => ['required', 'string', 'max:60'],
            'badge' => ['nullable', 'string', 'max:30'],
        ]);

        $item = MallItem::create($data);

        return response()->json(['success' => true, 'mall_item' => $item], 201);
    }

    public function deleteMallItem(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'content.manage');
        MallItem::findOrFail($id)->delete();

        return response()->json(['success' => true]);
    }

    public function support(Request $request): JsonResponse
    {
        $this->guard($request, 'support.manage');

        return response()->json([
            'success' => true,
            'questions' => AskedQuestion::with('user:id,name')->latest('id')->get(),
            'tickets' => SupportTicket::with('user:id,name')->latest('id')->get(),
        ]);
    }

    public function answerQuestion(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'support.manage');

        $data = $request->validate([
            'answer' => ['required', 'string', 'min:4', 'max:1500'],
        ]);

        $q = AskedQuestion::findOrFail($id);
        $q->update([
            'status' => 'Answered',
            'answer' => $data['answer'],
        ]);

        return response()->json(['success' => true, 'question' => $q->fresh('user:id,name')]);
    }

    public function updateTicketStatus(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'support.manage');

        $data = $request->validate([
            'status' => ['required', 'in:Open,In Progress,Resolved'],
        ]);

        $ticket = SupportTicket::findOrFail($id);
        $ticket->update(['status' => $data['status']]);

        return response()->json(['success' => true, 'ticket' => $ticket->fresh('user:id,name')]);
    }

    public function broadcastNotification(Request $request): JsonResponse
    {
        $this->guard($request, 'support.manage');

        $data = $request->validate([
            'title' => ['required', 'string', 'max:150'],
            'body' => ['required', 'string', 'max:500'],
            'type' => ['nullable', 'string', 'max:30'],
        ]);

        $customers = User::where('role', 'customer')->pluck('id');
        foreach ($customers as $cid) {
            UserNotification::create([
                'user_id' => $cid,
                'title' => $data['title'],
                'body' => $data['body'],
                'type' => $data['type'] ?? 'announcement',
                'unread' => true,
                'time_label' => 'Just now',
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => "Announcement sent to {$customers->count()} customer(s).",
        ], 201);
    }

    public function rolesIndex(Request $request): JsonResponse
    {
        $this->guard($request, 'roles.manage');

        $roles = Role::with('permissions:id,slug,name,group')
            ->withCount('users')
            ->orderBy('id')
            ->get();

        $permissions = Permission::orderBy('group')->orderBy('id')->get();

        return response()->json([
            'success' => true,
            'roles' => $roles,
            'permissions' => $permissions,
        ]);
    }

    public function storeRole(Request $request): JsonResponse
    {
        $this->guard($request, 'roles.manage');

        $data = $request->validate([
            'name' => ['required', 'string', 'min:2', 'max:100'],
            'description' => ['nullable', 'string', 'max:255'],
            'permission_slugs' => ['required', 'array', 'min:1'],
            'permission_slugs.*' => ['string', 'exists:permissions,slug'],
        ]);

        $slug = Str::slug($data['name'], '_');
        if (Role::where('slug', $slug)->exists()) {
            $slug .= '_'.random_int(10, 99);
        }

        $role = DB::transaction(function () use ($data, $slug) {
            $role = Role::create([
                'slug' => $slug,
                'name' => $data['name'],
                'description' => $data['description'] ?? null,
                'is_system' => false,
            ]);
            $permIds = Permission::whereIn('slug', $data['permission_slugs'])->pluck('id');
            $role->permissions()->sync($permIds);

            return $role->load('permissions:id,slug,name,group')->loadCount('users');
        });

        return response()->json(['success' => true, 'role' => $role], 201);
    }

    public function updateRole(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'roles.manage');

        $role = Role::findOrFail($id);
        if ($role->slug === 'super_admin') {
            return response()->json([
                'success' => false,
                'message' => 'Super Admin role retains full platform permissions.',
            ], 422);
        }

        $data = $request->validate([
            'name' => ['sometimes', 'string', 'min:2', 'max:100'],
            'description' => ['nullable', 'string', 'max:255'],
            'permission_slugs' => ['sometimes', 'array'],
            'permission_slugs.*' => ['string', 'exists:permissions,slug'],
        ]);

        $role->update(collect($data)->only(['name', 'description'])->toArray());
        if (isset($data['permission_slugs'])) {
            $permIds = Permission::whereIn('slug', $data['permission_slugs'])->pluck('id');
            $role->permissions()->sync($permIds);
        }

        return response()->json([
            'success' => true,
            'role' => $role->fresh(['permissions:id,slug,name,group'])->loadCount('users'),
        ]);
    }

    public function deleteRole(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'roles.manage');

        $role = Role::findOrFail($id);
        if ($role->is_system) {
            return response()->json([
                'success' => false,
                'message' => 'Built-in system roles cannot be deleted.',
            ], 422);
        }
        $role->delete();

        return response()->json(['success' => true]);
    }

    public function assignUserRoles(Request $request, int $id): JsonResponse
    {
        $this->guard($request, 'roles.manage');

        $target = User::findOrFail($id);
        $data = $request->validate([
            'role_slugs' => ['required', 'array'],
            'role_slugs.*' => ['string', 'exists:roles,slug'],
            'allow_permissions' => ['nullable', 'array'],
            'allow_permissions.*' => ['string', 'exists:permissions,slug'],
            'deny_permissions' => ['nullable', 'array'],
            'deny_permissions.*' => ['string', 'exists:permissions,slug'],
        ]);

        DB::transaction(function () use ($target, $data) {
            $roleIds = Role::whereIn('slug', $data['role_slugs'])->pluck('id');
            $target->rbacRoles()->sync($roleIds);

            $syncOverrides = [];
            foreach ($data['allow_permissions'] ?? [] as $slug) {
                if ($perm = Permission::where('slug', $slug)->first()) {
                    $syncOverrides[$perm->id] = ['allowed' => true];
                }
            }
            foreach ($data['deny_permissions'] ?? [] as $slug) {
                if ($perm = Permission::where('slug', $slug)->first()) {
                    $syncOverrides[$perm->id] = ['allowed' => false];
                }
            }
            $target->permissionOverrides()->sync($syncOverrides);

            if (!empty($data['role_slugs']) && $target->role === 'customer') {
                $target->update(['role' => 'admin']);
            }
        });

        $fresh = $target->fresh(['rbacRoles:id,slug,name', 'permissionOverrides:id,slug,name']);

        return response()->json([
            'success' => true,
            'message' => "Updated roles & permissions for {$fresh->name}.",
            'user_roles' => $fresh->roleSlugs(),
            'effective_permissions' => $fresh->effectivePermissions(),
        ]);
    }
}
