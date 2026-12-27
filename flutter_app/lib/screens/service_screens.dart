import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swami_astro/models/app_models.dart';
import 'package:swami_astro/screens/account_wallet_screens.dart';
import 'package:swami_astro/state/app_state.dart';
import 'package:swami_astro/theme/app_theme.dart';
import 'package:swami_astro/widgets/astro_widgets.dart';

class KundliScreen extends StatefulWidget {
  const KundliScreen({super.key});

  @override
  State<KundliScreen> createState() => _KundliScreenState();
}

class _KundliScreenState extends State<KundliScreen> {
  String _mode = 'report'; // report | list | wizard
  int _step = 1;
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController(text: '14 Aug 1996');
  final _tobCtrl = TextEditingController(text: '07:45 AM');
  final _pobCtrl = TextEditingController(text: 'Jaipur, Rajasthan');
  String _gender = 'Male';
  String _reportTab = 'General';
  String? _error;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final palette = state.palette;
    final activeKundli = state.kundlis.firstWhere(
      (k) => k.id == state.activeKundliId,
      orElse: () => state.kundlis.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_mode == 'wizard' ? 'Create Kundli (Step $_step/5)' : 'Kundli'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                if (_mode == 'wizard') {
                  _mode = 'report';
                } else {
                  _step = 1;
                  _nameCtrl.clear();
                  _error = null;
                  _mode = 'wizard';
                }
              });
            },
            child: Text(_mode == 'wizard' ? 'Report' : '+ Create'),
          ),
        ],
      ),
      body: _mode == 'wizard'
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: List.generate(9, (idx) {
                    if (idx.isOdd) {
                      final done = (idx ~/ 2) + 1 < _step;
                      return Expanded(child: Container(height: 2, color: done ? AppColors.success : AppColors.border));
                    }
                    final num = (idx ~/ 2) + 1;
                    final current = num == _step;
                    final done = num < _step;
                    return CircleAvatar(
                      radius: 15,
                      backgroundColor: done ? AppColors.success : current ? palette.primary : AppColors.white,
                      child: Text('$num', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: (done || current) ? Colors.white : AppColors.secondaryText)),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_error != null) ErrorBanner(message: _error!),
                      if (_step == 1) ...[
                        const Text('Hey there!\nWhat is your name?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),
                        TextField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'Enter Name')),
                      ],
                      if (_step == 2) ...[
                        const Text('Select Your birth date', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),
                        TextField(controller: _dobCtrl, decoration: const InputDecoration(labelText: 'Date of Birth')),
                      ],
                      if (_step == 3) ...[
                        const Text('Select Your birth time', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),
                        TextField(controller: _tobCtrl, decoration: const InputDecoration(labelText: 'Time of Birth')),
                      ],
                      if (_step == 4) ...[
                        const Text('Select Gender', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          children: ['Male', 'Female', 'Other'].map((g) => ChoiceChip(
                            label: Text(g),
                            selected: _gender == g,
                            onSelected: (_) => setState(() => _gender = g),
                          )).toList(),
                        ),
                      ],
                      if (_step == 5) ...[
                        const Text('Where were you born?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),
                        TextField(controller: _pobCtrl, decoration: const InputDecoration(labelText: 'Place of Birth', prefixIcon: Icon(Icons.search))),
                      ],
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          if (_step > 1) ...[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => setState(() => _step--),
                                child: const Text('Back'),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                if (_step == 1 && _nameCtrl.text.trim().isEmpty) {
                                  setState(() => _error = 'Please enter a name.');
                                  return;
                                }
                                setState(() => _error = null);
                                if (_step < 5) {
                                  setState(() => _step++);
                                } else {
                                  await state.createKundli(
                                    name: _nameCtrl.text.trim(),
                                    gender: _gender,
                                    dob: _dobCtrl.text.trim(),
                                    tob: _tobCtrl.text.trim(),
                                    pob: _pobCtrl.text.trim(),
                                  );
                                  if (!mounted) return;
                                  setState(() {
                                    _mode = 'report';
                                    _reportTab = 'Charts';
                                  });
                                }
                              },
                              child: Text(_step == 5 ? 'Generate Kundli' : 'Next'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: state.kundlis.map((k) {
                      final active = k.id == activeKundli.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${k.name} (${k.lagnaSign})'),
                          selected: active,
                          onSelected: (_) {
                            state.activeKundliId = k.id;
                            setState(() {});
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: ['General', 'Dosha', 'Remedies', 'Charts'].map((t) {
                    final active = _reportTab == t;
                    return Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _reportTab = t),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: active ? palette.primary : AppColors.border,
                                width: active ? 2.5 : 1,
                              ),
                            ),
                          ),
                          child: Text(
                            t,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                              color: active ? palette.deep : AppColors.secondaryText,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                if (_reportTab == 'General') ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${activeKundli.name} • ${activeKundli.lagnaSign} Lagna', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 6),
                        Text('Moon Rashi: ${activeKundli.moonSign} • Nakshatra: ${activeKundli.nakshatra}', style: TextStyle(color: palette.deep, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        const Text('Your Lagna and Nakshatra indicate steady leadership, clarity in long-term planning, and strong family bonds.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...activeKundli.dashas.map(
                    (d) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        color: d['active'] == true ? palette.light : AppColors.white,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d['planet'].toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text(d['period'].toString(), style: TextStyle(fontSize: 12, color: palette.deep, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(d['summary'].toString()),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                if (_reportTab == 'Dosha')
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          color: palette.light,
                          child: const Row(
                            children: [
                              Expanded(child: Text('Start', style: TextStyle(fontWeight: FontWeight.w700))),
                              Expanded(child: Text('End', style: TextStyle(fontWeight: FontWeight.w700))),
                              Expanded(child: Text('Sign', style: TextStyle(fontWeight: FontWeight.w700))),
                              Expanded(child: Text('Type', style: TextStyle(fontWeight: FontWeight.w700))),
                            ],
                          ),
                        ),
                        ...[
                          ['16-Feb-1996', '17-Apr-1998', 'Pisces', 'Rising'],
                          ['18-Apr-1998', '06-Jun-2000', 'Aries', 'Peak'],
                          ['31-Mar-2025', '16-Feb-2028', 'Aries', 'Peak'],
                        ].map((row) => Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: row.map((c) => Expanded(child: Text(c, style: const TextStyle(fontSize: 12)))).toList(),
                          ),
                        )),
                      ],
                    ),
                  ),
                if (_reportTab == 'Remedies')
                  ...['Surya Arghya (Morning Sun)', 'Hanuman Chalisa & Saturday Diya', 'Consult Acharya for Gemstone'].map(
                    (rem) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        child: Text(rem, style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                if (_reportTab == 'Charts') ...[
                  AppCard(
                    child: Column(
                      children: [
                        const Text('Lagna Chart (D1)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 10),
                        KundliChartWidget(houses: activeKundli.lagnaHouses, title: 'D1 LAGNA'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      children: [
                        const Text('Navamsa Chart (D9)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 10),
                        KundliChartWidget(houses: activeKundli.navamsaHouses, title: 'D9 NAVAMSA'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class KundliMatchingScreen extends StatefulWidget {
  const KundliMatchingScreen({super.key});

  @override
  State<KundliMatchingScreen> createState() => _KundliMatchingScreenState();
}

class _KundliMatchingScreenState extends State<KundliMatchingScreen> {
  final _boyCtrl = TextEditingController(text: 'Aarav Sharma');
  final _girlCtrl = TextEditingController(text: 'Ananya Iyer');
  int _score = 29;

  void _calculate() {
    final seed = (_boyCtrl.text + _girlCtrl.text).codeUnits.fold<int>(0, (a, b) => a + b);
    setState(() => _score = 24 + (seed % 10));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    return Scaffold(
      appBar: AppBar(title: const Text('Kundli Matching')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              children: [
                TextField(controller: _boyCtrl, decoration: const InputDecoration(labelText: "Boy's Name")),
                const SizedBox(height: 12),
                TextField(controller: _girlCtrl, decoration: const InputDecoration(labelText: "Girl's Name")),
                const SizedBox(height: 14),
                ElevatedButton(onPressed: _calculate, child: const Text('Calculate 36-Point Gun Milan')),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            color: palette.light,
            borderColor: palette.softBorder,
            child: Column(
              children: [
                const StatusBadge(label: 'AUSPICIOUS COMPATIBILITY', bg: AppColors.successSoft, fg: AppColors.success),
                const SizedBox(height: 8),
                Text('$_score / 36 Gunas', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: palette.deep)),
                Text('${_boyCtrl.text} & ${_girlCtrl.text} • No Manglik Conflict', style: const TextStyle(color: AppColors.secondaryText)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HoroscopeScreen extends StatefulWidget {
  const HoroscopeScreen({super.key});

  @override
  State<HoroscopeScreen> createState() => _HoroscopeScreenState();
}

class _HoroscopeScreenState extends State<HoroscopeScreen> {
  String _day = 'Today';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final sign = state.horoscopes.firstWhere((z) => z.id == state.selectedSignId, orElse: () => state.horoscopes[4]);

    return Scaffold(
      appBar: AppBar(title: Text('Horoscope • ${sign.name}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: state.horoscopes.map((z) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(z.name),
                    selected: z.id == sign.id,
                    onSelected: (_) => state.setSelectedSign(z.id),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: ['Yesterday', 'Today', 'Tomorrow'].map((d) {
              final active = _day == d;
              return Expanded(
                child: TextButton(
                  onPressed: () => setState(() => _day = d),
                  child: Text(d, style: TextStyle(fontWeight: active ? FontWeight.w800 : FontWeight.w500)),
                ),
              );
            }).toList(),
          ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${sign.name} (${sign.sanskrit}) • $_day', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(sign.daily),
                const SizedBox(height: 12),
                Text('Love: ${sign.scores['love']}%  •  Career: ${sign.scores['career']}%  •  Health: ${sign.scores['health']}%',
                    style: TextStyle(fontWeight: FontWeight.w700, color: state.palette.deep)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TarotScreen extends StatefulWidget {
  const TarotScreen({super.key});

  @override
  State<TarotScreen> createState() => _TarotScreenState();
}

class _TarotScreenState extends State<TarotScreen> {
  final List<bool> _open = [true, false, false];
  static const _cards = [
    {'pos': 'Past', 'name': 'The Sun', 'meaning': 'Radiant momentum cleared earlier uncertainty.'},
    {'pos': 'Present', 'name': 'The Star', 'meaning': 'A calm cycle of renewal and steady intuition.'},
    {'pos': 'Future', 'name': 'The Empress', 'meaning': 'Abundance and warm harmony blossom ahead.'},
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.watch<AppState>().palette;
    return Scaffold(
      appBar: AppBar(title: const Text('Tarot Reading')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: List.generate(3, (i) {
              final c = _cards[i];
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () => setState(() => _open[i] = true),
                    child: Container(
                      height: 145,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _open[i] ? AppColors.white : palette.primary,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: palette.deep, width: 1.5),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(c['pos']!, style: TextStyle(fontWeight: FontWeight.w700, color: _open[i] ? palette.deep : Colors.white)),
                          Icon(Icons.auto_awesome, color: _open[i] ? palette.primary : Colors.white, size: 28),
                          Text(_open[i] ? c['name']! : 'Tap to Flip', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: _open[i] ? AppColors.primaryText : Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          ...List.generate(3, (i) {
            if (!_open[i]) return const SizedBox.shrink();
            final c = _cards[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge(label: c['pos']!),
                    const SizedBox(height: 6),
                    Text(c['name']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(c['meaning']!),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class NumerologyScreen extends StatefulWidget {
  const NumerologyScreen({super.key});

  @override
  State<NumerologyScreen> createState() => _NumerologyScreenState();
}

class _NumerologyScreenState extends State<NumerologyScreen> {
  final _dayCtrl = TextEditingController(text: '14');

  int _reduce(int n) {
    var x = n.abs();
    while (x > 9) {
      x = x.toString().split('').fold(0, (a, b) => a + int.parse(b));
    }
    return x == 0 ? 9 : x;
  }

  @override
  Widget build(BuildContext context) {
    final mulank = _reduce(int.tryParse(_dayCtrl.text) ?? 5);
    return Scaffold(
      appBar: AppBar(title: const Text('Numerology')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppCard(
              child: Column(
                children: [
                  TextField(
                    controller: _dayCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Birth Day (1–31)'),
                  ),
                  const SizedBox(height: 16),
                  Text('Mulank (Birth Number): $mulank', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VastuScreen extends StatelessWidget {
  const VastuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const zones = [
      {'dir': 'North-East (Ishan)', 'tip': 'Keep clutter-free and bright for Pooja room & meditation.'},
      {'dir': 'East (Purva)', 'tip': 'Allow morning sunlight for study and living spaces.'},
      {'dir': 'South-East (Agneya)', 'tip': 'Ideal kitchen zone; cook facing East.'},
      {'dir': 'North (Uttara)', 'tip': 'Kubera workspace zone supporting steady cashflow.'},
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Vastu Consultation')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: zones.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) => AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(zones[i]['dir']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 4),
              Text(zones[i]['tip']!),
            ],
          ),
        ),
      ),
    );
  }
}

class AskQuestionScreen extends StatefulWidget {
  const AskQuestionScreen({super.key});

  @override
  State<AskQuestionScreen> createState() => _AskQuestionScreenState();
}

class _AskQuestionScreenState extends State<AskQuestionScreen> {
  final _qCtrl = TextEditingController();
  String _category = 'Career & Job';
  String? _error;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ask a Question (₹99)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_error != null) ErrorBanner(message: _error!),
                Wrap(
                  spacing: 8,
                  children: ['Career & Job', 'Marriage & Love', 'Finance'].map((c) {
                    return ChoiceChip(label: Text(c), selected: _category == c, onSelected: (_) => setState(() => _category = c));
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _qCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Write your question clearly...'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    if (_qCtrl.text.trim().length < 12) {
                      setState(() => _error = 'Please enter at least 12 characters.');
                      return;
                    }
                    final ok = state.submitQuestion(_category, _qCtrl.text.trim());
                    if (!ok) {
                      setState(() => _error = 'Insufficient balance (₹${state.user.walletBalance}). Need ₹99.');
                      return;
                    }
                    _qCtrl.clear();
                    setState(() => _error = null);
                    showAppToast(context, 'Prashna submitted!');
                  },
                  child: const Text('Submit Question (₹99)'),
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'Prashna History'),
          ...state.askedQuestions.map(
            (q) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [StatusBadge(label: q.category), StatusBadge(label: q.status)],
                    ),
                    const SizedBox(height: 8),
                    Text(q.question, style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (q.answer != null) ...[
                      const SizedBox(height: 6),
                      Text(q.answer!, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BlogListScreen extends StatelessWidget {
  const BlogListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final blogs = context.watch<AppState>().blogs;
    return Scaffold(
      appBar: AppBar(title: const Text('Astrology Blog')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: blogs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) {
          final b = blogs[i];
          return AppCard(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BlogDetailScreen(post: b))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(label: '${b.category} • ${b.views} views'),
                const SizedBox(height: 8),
                Text(b.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text(b.excerpt, style: const TextStyle(color: AppColors.secondaryText)),
                const SizedBox(height: 8),
                Text('${b.author} • ${b.date}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class BlogDetailScreen extends StatelessWidget {
  final BlogPost post;
  const BlogDetailScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Astrology Blog')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StatusBadge(label: post.category),
          const SizedBox(height: 10),
          Text(post.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('By ${post.author} • ${post.date}', style: const TextStyle(color: AppColors.secondaryText)),
          const SizedBox(height: 16),
          ...post.sections.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s['heading'].toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(s['body'].toString(), style: const TextStyle(height: 1.5)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AstromallScreen extends StatefulWidget {
  final String initialCategory;
  const AstromallScreen({super.key, this.initialCategory = 'All'});

  @override
  State<AstromallScreen> createState() => _AstromallScreenState();
}

class _AstromallScreenState extends State<AstromallScreen> {
  late String _cat = widget.initialCategory;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.mallItems.where((m) => _cat == 'All' || m.category == _cat).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Astromall & Pooja (₹${state.user.walletBalance})')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: ['All', 'Pooja', 'Healing', 'Yantra', 'Gemstone'].map((c) {
              return ChoiceChip(label: Text(c), selected: _cat == c, onSelected: (_) => setState(() => _cat = c));
            }).toList(),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge(label: item.category),
                    const SizedBox(height: 8),
                    Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(item.subtitle, style: const TextStyle(color: AppColors.secondaryText)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('₹${item.price}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: state.palette.deep)),
                        ElevatedButton(
                          onPressed: () {
                            if (state.placeMallOrder(item)) {
                              showAppToast(context, '${item.title} confirmed!');
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen()));
                            } else {
                              showAppToast(context, 'Insufficient wallet balance', isError: true);
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen()));
                            }
                          },
                          style: ElevatedButton.styleFrom(minimumSize: const Size(110, 40)),
                          child: Text(item.category == 'Pooja' ? 'Book Pooja' : 'Buy Now'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MembershipScreen extends StatelessWidget {
  const MembershipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Pass Membership')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppCard(
              color: state.palette.light,
              borderColor: state.palette.softBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusBadge(label: state.user.hasDailyPass ? 'ACTIVE MEMBER' : 'DAILY PASS'),
                  const SizedBox(height: 10),
                  const Text('Daily Astrologer Pass', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text('Unlock 10 complimentary chat minutes daily + 20% off Poojas & Reports.'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Monthly Daily Pass', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('₹199', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: state.user.hasDailyPass
                        ? null
                        : () {
                            if (state.activateDailyPass(false)) {
                              showAppToast(context, 'Monthly Daily Pass Activated!');
                            } else {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen()));
                            }
                          },
                    child: Text(state.user.hasDailyPass ? 'Active Now' : 'Activate Monthly Pass (₹199)'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LiveSessionsScreen extends StatelessWidget {
  const LiveSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final astro = state.astrologers.first;
    return Scaffold(
      appBar: AppBar(title: const Text('Live Astrology Session')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppCard(
              color: state.palette.light,
              child: Column(
                children: [
                  const StatusBadge(label: 'LIVE • 418 WATCHING', bg: AppColors.errorSoft, fg: AppColors.error),
                  const SizedBox(height: 16),
                  AstrologerAvatar(config: astro.avatarConfig, size: 84, online: true),
                  const SizedBox(height: 12),
                  Text(astro.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                  const Text('2027 Saturn Transit & Career Breakthroughs'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ConsultationScreen(astrologer: astro, mode: 'call'))),
                    icon: const Icon(Icons.call),
                    label: Text('Request 1-on-1 Call (₹${astro.pricePerMin}/min)'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
