<?php

namespace Database\Seeders;

use App\Models\AskedQuestion;
use App\Models\Astrologer;
use App\Models\AstrologerReview;
use App\Models\BlogPost;
use App\Models\Booking;
use App\Models\Consultation;
use App\Models\Kundli;
use App\Models\MallItem;
use App\Models\Permission;
use App\Models\Role;
use App\Models\User;
use App\Models\UserNotification;
use App\Models\WalletTransaction;
use App\Services\VedicAstroService;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::updateOrCreate(
            ['phone' => '9876543210'],
            [
                'role' => 'customer',
                'name' => 'Aarav Sharma',
                'email' => 'aarav.sharma@swamiastro.in',
                'password' => Hash::make('password123'),
                'gender' => 'Male',
                'dob' => '14 Aug 1996',
                'tob' => '07:45 AM',
                'pob' => 'Jaipur, Rajasthan',
                'rashi_id' => 'leo',
                'language' => 'en',
                'theme_color' => '#F57C00',
                'wallet_balance' => 450,
                'has_daily_pass' => false,
            ]
        );

        $astroUser = User::updateOrCreate(
            ['phone' => '9876540001'],
            [
                'role' => 'astrologer',
                'name' => 'Acharya Meera Sharma',
                'email' => 'meera.acharya@swamiastro.in',
                'password' => Hash::make('password123'),
                'gender' => 'Female',
                'dob' => '19 Nov 1986',
                'tob' => '06:15 AM',
                'pob' => 'Varanasi, Uttar Pradesh',
                'rashi_id' => 'scorpio',
                'language' => 'en',
                'theme_color' => '#F05A00',
                'wallet_balance' => 0,
                'has_daily_pass' => false,
            ]
        );

        // Exact 21 astrologers from icqznjcg_swamiastro.sql
        $rawAstrologers = [
            [1, 'Ms. Maeve Lesch', 'ms-maeve-lesch-659', 1, 13, 4.94, 110, 17061, 20, 30, 40, 1, 1, 'Quo nemo repudiandae perferendis voluptates. Laudantium laborum culpa voluptas velit temporibus ut officia.', ['Tamil', 'Marathi', 'English'], ['Vedic Astrology', 'KP Astrology'], 'Jyotish Acharya'],
            [2, 'Priscilla Jaskolski', 'priscilla-jaskolski-911', 0, 22, 4.38, 1432, 5750, 30, 40, 70, 1, 1, 'Similique voluptas consequatur est asperiores. Voluptatem accusamus enim incidunt tenetur illum culpa.', ['English', 'Gujarati'], ['Tarot Reading', 'Vedic Astrology'], 'Jyotish Acharya'],
            [3, 'Prof. Cooper Hansen', 'prof-cooper-hansen-855', 1, 5, 4.22, 1774, 9155, 25, 40, 40, 1, 1, 'Atque nulla et et sint aut recusandae. Debitis enim qui at nobis sequi aperiam veniam.', ['Tamil'], ['Tarot Reading', 'Vastu'], 'Jyotish Acharya'],
            [4, 'Glenda Olson', 'glenda-olson-566', 1, 20, 4.73, 255, 3776, 40, 30, 50, 1, 1, 'Quos molestiae consequatur ipsa consequuntur distinctio libero. Expedita aliquid quod animi assumenda voluptas sunt.', ['Gujarati', 'Marathi', 'Hindi'], ['Vedic Astrology', 'Nadi Astrology'], 'Jyotish Acharya'],
            [5, 'Charles Kassulke IV', 'charles-kassulke-iv-161', 1, 14, 4.40, 1745, 16340, 30, 40, 70, 0, 1, 'Provident provident placeat et alias unde officiis. Vitae consequatur minima et iure laborum delectus.', ['English', 'Tamil', 'Marathi'], ['Numerology', 'Nadi Astrology'], 'Jyotish Acharya'],
            [6, 'Kameron Kunze', 'kameron-kunze-121', 1, 6, 4.92, 2297, 4759, 50, 50, 70, 1, 1, 'Autem aut ea ratione quos aliquid eaque aperiam et. Mollitia dicta modi sed perspiciatis iusto distinctio voluptas.', ['Hindi', 'Gujarati'], ['KP Astrology', 'Lal Kitab', 'Vedic Astrology'], 'Jyotish Acharya'],
            [7, 'Ms. Kassandra Koepp', 'ms-kassandra-koepp-186', 1, 3, 4.84, 461, 12946, 30, 50, 70, 1, 1, 'Quis dolores qui omnis quia. Voluptate laborum unde est maxime commodi eveniet porro illo.', ['Hindi', 'Tamil'], ['KP Astrology', 'Vedic Astrology', 'Palmistry'], 'Jyotish Acharya'],
            [8, 'Ms. Maybelle Kemmer DDS', 'ms-maybelle-kemmer-dds-318', 1, 5, 3.84, 982, 13492, 25, 50, 90, 1, 1, 'Quia dicta voluptas quia. Sit natus porro et impedit.', ['Marathi'], ['Vedic Astrology'], 'Jyotish Acharya'],
            [9, 'Lucinda Orn', 'lucinda-orn-588', 1, 18, 4.31, 1785, 19559, 20, 40, 50, 1, 1, 'Temporibus minus odit praesentium similique et nisi ea. Facilis omnis quisquam ducimus accusamus.', ['Marathi', 'Tamil'], ['Vedic Astrology', 'Vastu'], 'Jyotish Acharya'],
            [10, 'Arturo Nader', 'arturo-nader-269', 0, 7, 3.90, 2310, 5870, 25, 40, 50, 1, 1, 'Maxime maiores et aut quia. Accusamus et repellendus consequuntur recusandae vel repellat nisi explicabo.', ['Gujarati', 'English'], ['Palmistry'], 'Jyotish Acharya'],
            [11, 'Jamaal Hyatt', 'jamaal-hyatt-278', 1, 23, 4.14, 1622, 9354, 20, 40, 90, 1, 1, 'Aspernatur vel perferendis consequatur voluptatum commodi hic. Dolores laboriosam deleniti maiores ea.', ['Marathi', 'English'], ['KP Astrology'], 'Jyotish Acharya'],
            [12, 'Herminio Kovacek', 'herminio-kovacek-064', 1, 7, 4.37, 614, 7294, 40, 50, 50, 1, 1, 'Dolores quis est ducimus sapiente fugiat maxime dolorem. Enim voluptates eius et quis quisquam veritatis perferendis.', ['Gujarati'], ['Palmistry', 'KP Astrology'], 'Jyotish Acharya'],
            [13, 'Angelo Fay', 'angelo-fay-072', 1, 20, 3.71, 68, 17254, 40, 60, 40, 1, 1, 'Eligendi et odio itaque ratione. Perferendis qui doloribus consequatur eos in molestiae inventore.', ['Marathi'], ['Numerology'], 'Jyotish Acharya'],
            [14, 'Edison Hayes', 'edison-hayes-026', 1, 17, 3.53, 846, 14927, 30, 30, 70, 1, 1, 'Suscipit rerum impedit ex at velit aspernatur iste deleniti. Sed illum unde ut omnis quia.', ['English', 'Hindi', 'Gujarati'], ['Lal Kitab'], 'Jyotish Acharya'],
            [15, 'Nigel Wolff', 'nigel-wolff-788', 1, 20, 4.54, 1225, 15811, 25, 30, 50, 1, 1, 'Est accusantium amet ea dicta officiis. Sed sed rerum assumenda sint velit nesciunt.', ['Tamil', 'Marathi', 'Gujarati'], ['Tarot Reading', 'KP Astrology', 'Numerology'], 'Jyotish Acharya'],
            [16, 'Ed Skiles II', 'ed-skiles-ii-657', 1, 25, 4.28, 38, 11069, 30, 50, 50, 1, 1, 'Tempora nemo maxime debitis et sapiente odio iusto. Magnam autem magni dolores nihil officiis ad dolores nostrum.', ['English', 'Tamil'], ['Tarot Reading', 'Palmistry', 'Vedic Astrology'], 'Jyotish Acharya'],
            [17, 'Novella Grant', 'novella-grant-676', 1, 10, 3.81, 1446, 9489, 50, 50, 40, 0, 1, 'Eum cum quae incidunt dolorem omnis in. Animi laudantium odio voluptates eum.', ['Hindi'], ['Nadi Astrology', 'Vastu'], 'Jyotish Acharya'],
            [18, 'Uriel Von', 'uriel-von-770', 1, 6, 4.22, 2449, 11208, 50, 60, 40, 0, 1, 'Rerum ea quo qui veniam recusandae repellendus velit. Neque nemo voluptatem sint eum maiores veniam animi.', ['Marathi'], ['KP Astrology'], 'Jyotish Acharya'],
            [19, 'Ms. Tiara Gulgowski DDS', 'ms-tiara-gulgowski-dds-114', 1, 14, 3.55, 1129, 5524, 25, 30, 50, 0, 1, 'Natus commodi quam magnam exercitationem iusto id saepe nemo. Doloremque harum a modi.', ['Gujarati', 'Hindi'], ['Vastu', 'Tarot Reading'], 'Jyotish Acharya'],
            [20, 'Berneice VonRueden', 'berneice-vonrueden-824', 0, 12, 4.67, 2052, 1660, 30, 60, 90, 1, 1, 'Sit voluptas sed ea earum impedit eum. Et quibusdam ipsum non autem temporibus minus impedit.', ['Marathi', 'Gujarati', 'English'], ['Nadi Astrology', 'Tarot Reading', 'Numerology'], 'Jyotish Acharya'],
            [21, 'Acharya Meera Sharma', 'acharya-meera-sharma', 1, 12, 4.90, 1840, 9200, 30, 40, 55, 1, 1, 'Vedic astrologer specializing in career, relationships, and remedial guidance.', ['Hindi', 'English'], ['Vedic Astrology', 'Kundli Matching', 'Career Astrology'], 'Jyotish Acharya, BHU'],
        ];

        $bgs = ['#FFF3E0', '#FCEFE6', '#FFF6E8', '#FFF0E5', '#FDF2E9', '#FFF4E6', '#FAF0E6'];
        $robes = ['#E65100', '#D84315', '#F57C00', '#EF6C00', '#BF360C'];
        $createdAstros = [];

        foreach ($rawAstrologers as $row) {
            [
                $id, $name, $slug, $verified, $exp, $rating, $reviewsCount, $totalConsults,
                $chatRate, $callRate, $videoRate, $online, $available, $bio, $langs, $specs, $edu
            ] = $row;

            $isFemale = str_starts_with($name, 'Ms.') || in_array($name, ['Priscilla Jaskolski', 'Glenda Olson', 'Lucinda Orn', 'Novella Grant', 'Berneice VonRueden', 'Acharya Meera Sharma'], true);

            $isMeera = $slug === 'acharya-meera-sharma';

            $createdAstros[] = Astrologer::updateOrCreate(
                ['slug' => $slug],
                [
                    'user_id' => $isMeera ? $astroUser->id : null,
                    'avatar_url' => null,
                    'name' => $name,
                    'title' => $specs[0].' Expert',
                    'city' => $isMeera ? 'Varanasi, Uttar Pradesh' : 'Jaipur, Rajasthan',
                    'experience_years' => $exp,
                    'specializations' => $specs,
                    'languages' => $langs,
                    'rating' => $rating,
                    'reviews_count' => $reviewsCount,
                    'consultations_count' => $totalConsults,
                    'price_per_min' => $chatRate,
                    'call_rate_per_minute' => $callRate,
                    'video_price_per_min' => $videoRate,
                    'commission_rate' => 25,
                    'online' => (bool) $online,
                    'is_available' => (bool) $available,
                    'availability_state' => $online ? 'online' : 'offline',
                    'status_text' => $online ? 'Online' : 'Offline',
                    'verified' => (bool) $verified,
                    'verification_status' => 'approved',
                    'verification_note' => 'Verified Acharya on Swami Astro.',
                    'is_celebrity' => $rating >= 4.7,
                    'modes' => ['chat', 'call', 'video'],
                    'bio' => $bio,
                    'credentials' => $edu,
                    'avatar_config' => [
                        'bg' => $bgs[$id % count($bgs)],
                        'skin' => '#E6A97E',
                        'hair' => '#3B2A1E',
                        'robe' => $robes[$id % count($robes)],
                        'isFemale' => $isFemale,
                        'hasTilak' => (bool) $verified,
                        'hasBeard' => !$isFemale && ($id % 2 === 1),
                    ],
                    'next_available' => $online ? 'Available Now' : 'Back Soon',
                    'gov_id_number' => $isMeera ? 'AADHAAR-8841-2201' : null,
                    'pan_number' => $isMeera ? 'ABCDE1234F' : null,
                    'bank_account_name' => $isMeera ? 'Meera Sharma' : null,
                    'bank_account_number' => $isMeera ? '50100489214521' : null,
                    'bank_ifsc' => $isMeera ? 'SBIN0001234' : null,
                ]
            );
        }

        if (AstrologerReview::count() === 0) {
            AstrologerReview::create([
                'astrologer_id' => $createdAstros[20]->id,
                'user_id' => $user->id,
                'author_name' => 'Siddharth Verma',
                'rating' => 5,
                'date_label' => '2 days ago',
                'comment' => 'Accurate career & Kundli matching insights from Acharya Meera Sharma.',
                'tag' => 'Career',
            ]);
            AstrologerReview::create([
                'astrologer_id' => $createdAstros[0]->id,
                'user_id' => $user->id,
                'author_name' => 'Karthik Rajan',
                'rating' => 5,
                'date_label' => '1 day ago',
                'comment' => 'Very clear KP & Vedic guidance.',
                'tag' => 'Vedic',
            ]);
        }

        $user->savedAstrologers()->syncWithoutDetaching([$createdAstros[20]->id, $createdAstros[0]->id]);

        if (Kundli::count() === 0) {
            foreach ([
                ['name' => 'Aarav Sharma', 'gender' => 'Male', 'dob' => '14 Aug 1996', 'tob' => '07:45 AM', 'pob' => 'Jaipur, Rajasthan'],
                ['name' => 'Ananya Sharma', 'gender' => 'Female', 'dob' => '22 Nov 1998', 'tob' => '04:20 PM', 'pob' => 'Pune, Maharashtra'],
            ] as $k) {
                $chart = VedicAstroService::buildKundliChart($k['name'], $k['dob'], $k['tob']);
                Kundli::create(array_merge($k, ['user_id' => $user->id], $chart));
            }
        }

        if (WalletTransaction::count() === 0) {
            WalletTransaction::create([
                'txn_id' => 'TXN98241',
                'user_id' => $user->id,
                'title' => 'Wallet Recharge',
                'subtitle' => 'UPI • Google Pay (+ ₹75 Bonus)',
                'amount' => 575,
                'bonus' => 75,
                'type' => 'credit',
                'status' => 'Success',
                'method' => 'UPI',
            ]);
            WalletTransaction::create([
                'txn_id' => 'TXN98190',
                'user_id' => $user->id,
                'title' => 'Chat • Acharya Meera Sharma',
                'subtitle' => '6 mins @ ₹30/min',
                'amount' => 180,
                'bonus' => 0,
                'type' => 'debit',
                'status' => 'Success',
                'method' => 'Wallet',
            ]);
        }

        if (Consultation::count() === 0) {
            Consultation::create([
                'user_id' => $user->id,
                'astrologer_id' => $createdAstros[20]->id,
                'mode' => 'chat',
                'duration_mins' => 6,
                'cost' => 180,
                'status' => 'Completed',
                'last_message' => 'Shubham Bhavatu! Your Guru-Shani Antardasha supports the April transition.',
                'messages' => [
                    ['sender' => 'astro', 'text' => 'Namaste Aarav! Your Guru-Shani Antardasha supports the April transition.', 'time' => '10:15 AM'],
                ],
            ]);
        }

        if (Booking::count() === 0) {
            Booking::create([
                'booking_code' => 'BK-4021',
                'user_id' => $user->id,
                'astrologer_id' => $createdAstros[20]->id,
                'mode' => 'Video',
                'date' => '29 Dec 2026',
                'slot' => '06:30 PM',
                'duration_mins' => 15,
                'price' => 825,
                'status' => 'Upcoming',
            ]);
        }

        if (MallItem::count() === 0) {
            MallItem::insert([
                ['title' => 'Theta Healing & Aura Cleansing', 'category' => 'Healing', 'subtitle' => '1-on-1 energy balancing session for mental peace & focus', 'price' => 499, 'original_price' => 799, 'duration_or_spec' => '30 Mins Live', 'badge' => 'Popular'],
                ['title' => 'Maha Rudrabhishek Pooja', 'category' => 'Pooja', 'subtitle' => 'Performed in Kashi with personalized Sankalpa & live darshan link', 'price' => 1100, 'original_price' => 1500, 'duration_or_spec' => 'Includes Prasad', 'badge' => 'Auspicious'],
                ['title' => 'Navagraha Shanti & Dosha Nivaran', 'category' => 'Pooja', 'subtitle' => 'Vedic mantra jaap to harmonize Saturn, Rahu & Mangal placements', 'price' => 1499, 'original_price' => 2100, 'duration_or_spec' => '2 Hrs Sankalpa', 'badge' => null],
                ['title' => 'Energized Shree Yantra (Panchdhatu)', 'category' => 'Yantra', 'subtitle' => 'Abhimantrit by Varanasi Acharyas for home altar & workspace', 'price' => 899, 'original_price' => 1299, 'duration_or_spec' => 'Lab Certified', 'badge' => null],
                ['title' => '5 Mukhi Nepal Rudraksha Mala', 'category' => 'Gemstone', 'subtitle' => 'Lab-tested sacred bead for calm meditation', 'price' => 699, 'original_price' => 999, 'duration_or_spec' => 'X-Ray Certified', 'badge' => null],
            ]);
        }

        if (BlogPost::count() === 0) {
            BlogPost::create([
                'title' => 'This Should Be Your Ideal Job As Per Tarot & Planetary Houses',
                'excerpt' => 'Get started today and explore the celestial wisdom that awaits your career.',
                'author' => 'Acharya Meera Sharma',
                'views' => 1230,
                'read_mins' => 4,
                'category' => 'Career & Tarot',
                'published_label' => '26 Dec 2026',
                'sections' => [
                    ['heading' => 'How the 10th House & Tarot Guide Your Career Path', 'body' => 'In Vedic astrology, the 10th house (Karma Bhava) governs authority, profession, and public recognition.'],
                    ['heading' => 'Practical Timing Tip', 'body' => 'Use Abhijit Muhurat (midday) for sending final acceptance letters or launching new ventures.'],
                ],
            ]);
            BlogPost::create([
                'title' => 'Understanding Shani Sade Sati Without Fear: Phases & Remedies',
                'excerpt' => 'Rising, Peak, and Setting phases explained with practical karma-oriented guidance.',
                'author' => 'Ms. Maeve Lesch',
                'views' => 940,
                'read_mins' => 5,
                'category' => 'Vedic Jyotish',
                'published_label' => '23 Dec 2026',
                'sections' => [
                    ['heading' => 'What Sade Sati Actually Measures', 'body' => 'Sade Sati occurs when Saturn transits the 12th, 1st, and 2nd houses from your natal Moon sign.'],
                ],
            ]);
        }

        if (AskedQuestion::count() === 0) {
            AskedQuestion::create([
                'user_id' => $user->id,
                'category' => 'Career & Job',
                'question' => 'Will switching to a product leadership role in Q2 2027 be favorable?',
                'status' => 'Answered',
                'answer' => 'Jupiter transiting your 11th house supports a role upgrade between March and May 2027.',
            ]);
        }

        if (UserNotification::count() === 0) {
            UserNotification::create([
                'user_id' => $user->id,
                'title' => 'Your Daily Leo Horoscope is Ready',
                'body' => 'Surya illuminates your 10th house today. Tap to check your lucky colour & Abhijit Muhurat.',
                'type' => 'horoscope',
                'unread' => true,
                'time_label' => '15m ago',
            ]);
            UserNotification::create([
                'user_id' => $user->id,
                'title' => 'Acharya Meera Sharma is Live Now',
                'body' => '418 seekers watching “2027 Saturn Transit & Career Breakthroughs”.',
                'type' => 'live',
                'unread' => true,
                'time_label' => '1h ago',
            ]);
        }

        // Seed RBAC Permissions & System Roles
        $permDefinitions = [
            ['admin.dashboard.view', 'View Admin Overview', 'analytics'],
            ['astrologers.kyc.review', 'Approve & Reject Astrologer KYC', 'kyc'],
            ['astrologers.manage', 'Manage Astrologer Rates & Commission', 'astrologers'],
            ['payouts.manage', 'Settle & Reject Bank Payouts', 'payouts'],
            ['users.manage', 'Manage Users, Wallets & Suspensions', 'users'],
            ['consultations.monitor', 'Monitor Live Sessions, Bookings & Orders', 'consultations'],
            ['content.manage', 'Publish Blogs & Astromall Items', 'content'],
            ['support.manage', 'Answer Questions, Tickets & Broadcasts', 'support'],
            ['roles.manage', 'Create Roles & Assign Permissions', 'roles'],
        ];

        $permModels = [];
        foreach ($permDefinitions as [$slug, $name, $group]) {
            $permModels[$slug] = Permission::updateOrCreate(
                ['slug' => $slug],
                ['name' => $name, 'group' => $group]
            );
        }

        $roleDefinitions = [
            'super_admin' => [
                'name' => 'Super Admin',
                'description' => 'Unrestricted platform access across KYC, finance, users, content & RBAC.',
                'perms' => array_keys($permModels),
            ],
            'admin' => [
                'name' => 'Operations Admin',
                'description' => 'Full platform operations without role-hierarchy editing.',
                'perms' => [
                    'admin.dashboard.view',
                    'astrologers.kyc.review',
                    'astrologers.manage',
                    'payouts.manage',
                    'users.manage',
                    'consultations.monitor',
                    'content.manage',
                    'support.manage',
                ],
            ],
            'kyc_reviewer' => [
                'name' => 'KYC Reviewer',
                'description' => 'Verify Acharya onboarding documents, Gov IDs & PAN details.',
                'perms' => ['admin.dashboard.view', 'astrologers.kyc.review'],
            ],
            'finance_manager' => [
                'name' => 'Finance Manager',
                'description' => 'Settle bank payouts, edit commissions & adjust customer wallets.',
                'perms' => ['admin.dashboard.view', 'payouts.manage', 'astrologers.manage', 'users.manage'],
            ],
            'support_agent' => [
                'name' => 'Support & Content Desk',
                'description' => 'Resolve tickets, answer Q&A, publish blogs & broadcast notices.',
                'perms' => ['admin.dashboard.view', 'support.manage', 'content.manage', 'consultations.monitor'],
            ],
        ];

        $seededRoles = [];
        foreach ($roleDefinitions as $slug => $cfg) {
            $role = Role::updateOrCreate(
                ['slug' => $slug],
                ['name' => $cfg['name'], 'description' => $cfg['description'], 'is_system' => true]
            );
            $role->permissions()->sync(collect($cfg['perms'])->map(fn ($p) => $permModels[$p]->id)->all());
            $seededRoles[$slug] = $role;
        }

        $superAdmin = User::updateOrCreate(
            ['phone' => '9000000001'],
            [
                'role' => 'super_admin',
                'name' => 'Swami Super Admin',
                'email' => 'admin@swamiastro.in',
                'password' => Hash::make('password123'),
                'gender' => 'Male',
                'pob' => 'New Delhi, India',
                'language' => 'en',
                'wallet_balance' => 0,
            ]
        );
        $superAdmin->rbacRoles()->sync([$seededRoles['super_admin']->id]);

        $kycUser = User::updateOrCreate(
            ['phone' => '9000000002'],
            [
                'role' => 'admin',
                'name' => 'Rohan KYC Reviewer',
                'email' => 'kyc@swamiastro.in',
                'password' => Hash::make('password123'),
                'gender' => 'Male',
                'pob' => 'Jaipur, India',
                'language' => 'en',
                'wallet_balance' => 0,
            ]
        );
        $kycUser->rbacRoles()->sync([$seededRoles['kyc_reviewer']->id]);
    }
}
