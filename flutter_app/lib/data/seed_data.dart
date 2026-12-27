import 'package:swami_astro/models/app_models.dart';

class SeedData {
  static const languages = [
    {'code': 'en', 'name': 'English', 'native': 'English', 'greeting': 'Namaste'},
    {'code': 'hi', 'name': 'Hindi', 'native': 'हिन्दी', 'greeting': 'नमस्ते'},
    {'code': 'mr', 'name': 'Marathi', 'native': 'मराठी', 'greeting': 'नमस्कार'},
    {'code': 'ta', 'name': 'Tamil', 'native': 'தமிழ்', 'greeting': 'வணக்கம்'},
    {'code': 'te', 'name': 'Telugu', 'native': 'తెలుగు', 'greeting': 'నమస్కారం'},
    {'code': 'gu', 'name': 'Gujarati', 'native': 'ગુજરાતી', 'greeting': 'નમસ્તે'},
    {'code': 'bn', 'name': 'Bengali', 'native': 'বাংলা', 'greeting': 'নমস্কার'},
  ];

  static const themeSwatches = [
    {'name': 'Swami Orange', 'hex': '#F57C00', 'value': 0xFFF57C00},
    {'name': 'Deep Saffron', 'hex': '#E65100', 'value': 0xFFE65100},
    {'name': 'Royal Indigo', 'hex': '#3B1E7A', 'value': 0xFF3B1E7A},
    {'name': 'Celestial Blue', 'hex': '#009FE3', 'value': 0xFF009FE3},
    {'name': 'Emerald Sage', 'hex': '#2E9D62', 'value': 0xFF2E9D62},
    {'name': 'Crimson', 'hex': '#D63B3B', 'value': 0xFFD63B3B},
    {'name': 'Amber Gold', 'hex': '#D9822B', 'value': 0xFFD9822B},
    {'name': 'Teal', 'hex': '#00897B', 'value': 0xFF00897B},
  ];

  static const panchang = {
    'date_label': 'Sunday, 27 Dec 2026',
    'vikram_samvat': 'Vikram Samvat 2083 • Pausha Shukla Paksha',
    'tithi': 'Shukla Ashtami (till 07:42 PM)',
    'nakshatra': 'Uttara Bhadrapada',
    'yoga': 'Variyan Yoga',
    'sunrise': '07:11 AM',
    'sunset': '05:32 PM',
    'rahu_kaal': '04:14 PM – 05:32 PM',
    'abhijit_muhurat': '12:01 PM – 12:43 PM',
  };

  static const List<ZodiacSign> horoscopes = [
    ZodiacSign(id: 'aries', name: 'Aries', sanskrit: 'Mesha', dates: 'Mar 21 – Apr 19', ruler: 'Mars (Mangal)', luckyColor: 'Saffron Orange', luckyNumber: 9, daily: 'Moon transits your auspicious 9th house today. Bold initiatives at work gain senior approval.', scores: {'love': 84, 'career': 91, 'health': 86, 'finance': 79}),
    ZodiacSign(id: 'taurus', name: 'Taurus', sanskrit: 'Vrishabha', dates: 'Apr 20 – May 20', ruler: 'Venus (Shukra)', luckyColor: 'Ivory White', luckyNumber: 6, daily: 'Venus strengthens creative diplomacy and financial clarity.', scores: {'love': 90, 'career': 82, 'health': 88, 'finance': 92}),
    ZodiacSign(id: 'gemini', name: 'Gemini', sanskrit: 'Mithuna', dates: 'May 21 – Jun 20', ruler: 'Mercury (Budha)', luckyColor: 'Emerald Green', luckyNumber: 5, daily: 'Budha sharpens your communication and negotiation skills.', scores: {'love': 80, 'career': 89, 'health': 81, 'finance': 83}),
    ZodiacSign(id: 'cancer', name: 'Cancer', sanskrit: 'Karka', dates: 'Jun 21 – Jul 22', ruler: 'Moon (Chandra)', luckyColor: 'Pearl Cream', luckyNumber: 2, daily: 'Emotional intuition is remarkably sharp today.', scores: {'love': 88, 'career': 78, 'health': 85, 'finance': 80}),
    ZodiacSign(id: 'leo', name: 'Leo', sanskrit: 'Simha', dates: 'Jul 23 – Aug 22', ruler: 'Sun (Surya)', luckyColor: 'Amber Gold', luckyNumber: 1, daily: 'Surya illuminates your leadership aura. Recognition arrives in a team setting.', scores: {'love': 83, 'career': 94, 'health': 87, 'finance': 85}),
    ZodiacSign(id: 'virgo', name: 'Virgo', sanskrit: 'Kanya', dates: 'Aug 23 – Sep 22', ruler: 'Mercury (Budha)', luckyColor: 'Warm Olive', luckyNumber: 5, daily: 'Precision and discipline reward you today.', scores: {'love': 79, 'career': 90, 'health': 91, 'finance': 86}),
    ZodiacSign(id: 'libra', name: 'Libra', sanskrit: 'Tula', dates: 'Sep 23 – Oct 22', ruler: 'Venus (Shukra)', luckyColor: 'Rose Quartz', luckyNumber: 6, daily: 'Harmony returns to close partnerships.', scores: {'love': 92, 'career': 83, 'health': 84, 'finance': 81}),
    ZodiacSign(id: 'scorpio', name: 'Scorpio', sanskrit: 'Vrishchika', dates: 'Oct 23 – Nov 21', ruler: 'Mars (Mangal)', luckyColor: 'Deep Vermilion', luckyNumber: 9, daily: 'Deep focus uncovers a hidden opportunity at work.', scores: {'love': 85, 'career': 88, 'health': 80, 'finance': 87}),
    ZodiacSign(id: 'sagittarius', name: 'Sagittarius', sanskrit: 'Dhanu', dates: 'Nov 22 – Dec 21', ruler: 'Jupiter (Guru)', luckyColor: 'Turmeric Yellow', luckyNumber: 3, daily: 'Guru brings optimism, mentorship, and auspicious travel news.', scores: {'love': 87, 'career': 89, 'health': 88, 'finance': 90}),
    ZodiacSign(id: 'capricorn', name: 'Capricorn', sanskrit: 'Makara', dates: 'Dec 22 – Jan 19', ruler: 'Saturn (Shani)', luckyColor: 'Slate Navy', luckyNumber: 8, daily: 'Shani rewards quiet consistency today.', scores: {'love': 78, 'career': 93, 'health': 82, 'finance': 89}),
    ZodiacSign(id: 'aquarius', name: 'Aquarius', sanskrit: 'Kumbha', dates: 'Jan 20 – Feb 18', ruler: 'Saturn (Shani)', luckyColor: 'Sky Indigo', luckyNumber: 8, daily: 'Original ideas spark enthusiasm in group discussions.', scores: {'love': 82, 'career': 87, 'health': 83, 'finance': 85}),
    ZodiacSign(id: 'pisces', name: 'Pisces', sanskrit: 'Meena', dates: 'Feb 19 – Mar 20', ruler: 'Jupiter (Guru)', luckyColor: 'Saffron Gold', luckyNumber: 3, daily: 'Compassion and intuition guide every interaction.', scores: {'love': 91, 'career': 84, 'health': 86, 'finance': 82}),
  ];

  static final List<Astrologer> astrologers = [
    _makeAstro(1, 'Ms. Maeve Lesch', 'ms-maeve-lesch-659', true, 13, 4.94, 110, 17061, 20, 30, 40, true, 'Quo nemo repudiandae perferendis voluptates. Laudantium laborum culpa voluptas velit temporibus ut officia.', ['Tamil', 'Marathi', 'English'], ['Vedic Astrology', 'KP Astrology'], 'Jyotish Acharya', female: true),
    _makeAstro(2, 'Priscilla Jaskolski', 'priscilla-jaskolski-911', false, 22, 4.38, 1432, 5750, 30, 40, 70, true, 'Similique voluptas consequatur est asperiores. Voluptatem accusamus enim incidunt tenetur illum culpa.', ['English', 'Gujarati'], ['Tarot Reading', 'Vedic Astrology'], 'Jyotish Acharya', female: true),
    _makeAstro(3, 'Prof. Cooper Hansen', 'prof-cooper-hansen-855', true, 5, 4.22, 1774, 9155, 25, 40, 40, true, 'Atque nulla et et sint aut recusandae. Debitis enim qui at nobis sequi aperiam veniam.', ['Tamil'], ['Tarot Reading', 'Vastu'], 'Jyotish Acharya'),
    _makeAstro(4, 'Glenda Olson', 'glenda-olson-566', true, 20, 4.73, 255, 3776, 40, 30, 50, true, 'Quos molestiae consequatur ipsa consequuntur distinctio libero. Expedita aliquid quod animi assumenda voluptas sunt.', ['Gujarati', 'Marathi', 'Hindi'], ['Vedic Astrology', 'Nadi Astrology'], 'Jyotish Acharya', female: true),
    _makeAstro(5, 'Charles Kassulke IV', 'charles-kassulke-iv-161', true, 14, 4.40, 1745, 16340, 30, 40, 70, false, 'Provident provident placeat et alias unde officiis. Vitae consequatur minima et iure laborum delectus.', ['English', 'Tamil', 'Marathi'], ['Numerology', 'Nadi Astrology'], 'Jyotish Acharya'),
    _makeAstro(6, 'Kameron Kunze', 'kameron-kunze-121', true, 6, 4.92, 2297, 4759, 50, 50, 70, true, 'Autem aut ea ratione quos aliquid eaque aperiam et. Mollitia dicta modi sed perspiciatis iusto distinctio voluptas.', ['Hindi', 'Gujarati'], ['KP Astrology', 'Lal Kitab', 'Vedic Astrology'], 'Jyotish Acharya'),
    _makeAstro(7, 'Ms. Kassandra Koepp', 'ms-kassandra-koepp-186', true, 3, 4.84, 461, 12946, 30, 50, 70, true, 'Quis dolores qui omnis quia. Voluptate laborum unde est maxime commodi eveniet porro illo.', ['Hindi', 'Tamil'], ['KP Astrology', 'Vedic Astrology', 'Palmistry'], 'Jyotish Acharya', female: true),
    _makeAstro(8, 'Ms. Maybelle Kemmer DDS', 'ms-maybelle-kemmer-dds-318', true, 5, 3.84, 982, 13492, 25, 50, 90, true, 'Quia dicta voluptas quia. Sit natus porro et impedit.', ['Marathi'], ['Vedic Astrology'], 'Jyotish Acharya', female: true),
    _makeAstro(9, 'Lucinda Orn', 'lucinda-orn-588', true, 18, 4.31, 1785, 19559, 20, 40, 50, true, 'Temporibus minus odit praesentium similique et nisi ea. Facilis omnis quisquam ducimus accusamus.', ['Marathi', 'Tamil'], ['Vedic Astrology', 'Vastu'], 'Jyotish Acharya', female: true),
    _makeAstro(10, 'Arturo Nader', 'arturo-nader-269', false, 7, 3.90, 2310, 5870, 25, 40, 50, true, 'Maxime maiores et aut quia. Accusamus et repellendus consequuntur recusandae vel repellat nisi explicabo.', ['Gujarati', 'English'], ['Palmistry'], 'Jyotish Acharya'),
    _makeAstro(11, 'Jamaal Hyatt', 'jamaal-hyatt-278', true, 23, 4.14, 1622, 9354, 20, 40, 90, true, 'Aspernatur vel perferendis consequatur voluptatum commodi hic. Dolores laboriosam deleniti maiores ea.', ['Marathi', 'English'], ['KP Astrology'], 'Jyotish Acharya'),
    _makeAstro(12, 'Herminio Kovacek', 'herminio-kovacek-064', true, 7, 4.37, 614, 7294, 40, 50, 50, true, 'Dolores quis est ducimus sapiente fugiat maxime dolorem. Enim voluptates eius et quis quisquam veritatis perferendis.', ['Gujarati'], ['Palmistry', 'KP Astrology'], 'Jyotish Acharya'),
    _makeAstro(13, 'Angelo Fay', 'angelo-fay-072', true, 20, 3.71, 68, 17254, 40, 60, 40, true, 'Eligendi et odio itaque ratione. Perferendis qui doloribus consequatur eos in molestiae inventore.', ['Marathi'], ['Numerology'], 'Jyotish Acharya'),
    _makeAstro(14, 'Edison Hayes', 'edison-hayes-026', true, 17, 3.53, 846, 14927, 30, 30, 70, true, 'Suscipit rerum impedit ex at velit aspernatur iste deleniti. Sed illum unde ut omnis quia.', ['English', 'Hindi', 'Gujarati'], ['Lal Kitab'], 'Jyotish Acharya'),
    _makeAstro(15, 'Nigel Wolff', 'nigel-wolff-788', true, 20, 4.54, 1225, 15811, 25, 30, 50, true, 'Est accusantium amet ea dicta officiis. Sed sed rerum assumenda sint velit nesciunt.', ['Tamil', 'Marathi', 'Gujarati'], ['Tarot Reading', 'KP Astrology', 'Numerology'], 'Jyotish Acharya'),
    _makeAstro(16, 'Ed Skiles II', 'ed-skiles-ii-657', true, 25, 4.28, 38, 11069, 30, 50, 50, true, 'Tempora nemo maxime debitis et sapiente odio iusto. Magnam autem magni dolores nihil officiis ad dolores nostrum.', ['English', 'Tamil'], ['Tarot Reading', 'Palmistry', 'Vedic Astrology'], 'Jyotish Acharya'),
    _makeAstro(17, 'Novella Grant', 'novella-grant-676', true, 10, 3.81, 1446, 9489, 50, 50, 40, false, 'Eum cum quae incidunt dolorem omnis in. Animi laudantium odio voluptates eum.', ['Hindi'], ['Nadi Astrology', 'Vastu'], 'Jyotish Acharya', female: true),
    _makeAstro(18, 'Uriel Von', 'uriel-von-770', true, 6, 4.22, 2449, 11208, 50, 60, 40, false, 'Rerum ea quo qui veniam recusandae repellendus velit. Neque nemo voluptatem sint eum maiores veniam animi.', ['Marathi'], ['KP Astrology'], 'Jyotish Acharya'),
    _makeAstro(19, 'Ms. Tiara Gulgowski DDS', 'ms-tiara-gulgowski-dds-114', true, 14, 3.55, 1129, 5524, 25, 30, 50, false, 'Natus commodi quam magnam exercitationem iusto id saepe nemo. Doloremque harum a modi.', ['Gujarati', 'Hindi'], ['Vastu', 'Tarot Reading'], 'Jyotish Acharya', female: true),
    _makeAstro(20, 'Berneice VonRueden', 'berneice-vonrueden-824', false, 12, 4.67, 2052, 1660, 30, 60, 90, true, 'Sit voluptas sed ea earum impedit eum. Et quibusdam ipsum non autem temporibus minus impedit.', ['Marathi', 'Gujarati', 'English'], ['Nadi Astrology', 'Tarot Reading', 'Numerology'], 'Jyotish Acharya', female: true),
    _makeAstro(21, 'Acharya Meera Sharma', 'acharya-meera-sharma', true, 12, 4.90, 1840, 9200, 30, 40, 55, true, 'Vedic astrologer specializing in career, relationships, and remedial guidance.', ['Hindi', 'English'], ['Vedic Astrology', 'Kundli Matching', 'Career Astrology'], 'Jyotish Acharya, BHU', female: true),
  ];

  static Astrologer _makeAstro(
    int id,
    String name,
    String slug,
    bool verified,
    int exp,
    double rating,
    int reviewsCount,
    int consults,
    int chatRate,
    int callRate,
    int videoRate,
    bool online,
    String bio,
    List<String> langs,
    List<String> specs,
    String edu, {
    bool female = false,
  }) {
    const bgs = [0xFFFFF3E0, 0xFFFCEFE6, 0xFFFFF6E8, 0xFFFFF0E5, 0xFFFDF2E9];
    const robes = [0xFFE65100, 0xFFD84315, 0xFFF57C00, 0xFFEF6C00, 0xFFBF360C];
    return Astrologer(
      id: id,
      slug: slug,
      name: name,
      title: '${specs.first} Expert',
      experienceYears: exp,
      specializations: specs,
      languages: langs,
      rating: rating,
      reviewsCount: reviewsCount,
      consultationsCount: consults,
      pricePerMin: chatRate,
      callPricePerMin: callRate,
      videoPricePerMin: videoRate,
      online: online,
      verified: verified,
      statusText: online ? 'Online' : 'Offline',
      isCelebrity: rating >= 4.7,
      modes: const ['chat', 'call', 'video'],
      bio: bio,
      credentials: edu,
      avatarConfig: {
        'bg': bgs[id % bgs.length],
        'robe': robes[id % robes.length],
        'female': female,
      },
      nextAvailable: online ? 'Available Now' : 'Back Soon',
      reviews: const [
        AstrologerReview(author: 'Siddharth Verma', rating: 5, date: '2 days ago', comment: 'Insightful consultation and practical guidance.', tag: 'Vedic'),
      ],
    );
  }

  static KundliRecord buildKundli(int id, String name, String gender, String dob, String tob, String pob) {
    final seed = (dob + tob + name).codeUnits.fold<int>(0, (a, b) => a + b);
    final lagnaNum = (seed % 12) + 1;
    const signs = ['Aries', 'Taurus', 'Gemini', 'Cancer', 'Leo', 'Virgo', 'Libra', 'Scorpio', 'Sagittarius', 'Capricorn', 'Aquarius', 'Pisces'];
    const naks = ['Rohini', 'Ashwini', 'Pushya', 'Swati', 'Anuradha', 'Revati'];
    const pMap = {
      1: ['As'],
      2: ['Ve'],
      3: ['Me', 'Su'],
      4: ['Mo'],
      5: ['Ju'],
      7: ['Ra'],
      9: ['Ma'],
      10: ['Sa'],
      12: ['Ke'],
    };

    final lagnaHouses = List.generate(12, (idx) {
      final house = idx + 1;
      final signNumber = ((lagnaNum - 1 + idx) % 12) + 1;
      final rot = ((house + (seed % 3)) % 12) + 1;
      return ChartHouse(
        house: house,
        signNumber: signNumber,
        planets: house == 1 ? ['As'] : (pMap[rot] ?? []),
      );
    });

    final navStart = ((lagnaNum + 4) % 12) + 1;
    final d9Map = {
      1: ['As', 'Ju'],
      2: ['Mo'],
      4: ['Su'],
      5: ['Ve', 'Me'],
      7: ['Sa'],
      9: ['Ma'],
      10: ['Ra'],
      (seed % 2 == 0 ? 11 : 12): ['Ke'],
    };
    final navHouses = List.generate(12, (idx) {
      final house = idx + 1;
      return ChartHouse(
        house: house,
        signNumber: ((navStart - 1 + idx) % 12) + 1,
        planets: d9Map[house] ?? [],
      );
    });

    return KundliRecord(
      id: id,
      name: name,
      gender: gender,
      dob: dob,
      tob: tob,
      pob: pob,
      lagnaSign: signs[lagnaNum - 1],
      moonSign: signs[(lagnaNum + 2) % 12],
      nakshatra: naks[seed % naks.length],
      lagnaHouses: lagnaHouses,
      navamsaHouses: navHouses,
      planets: [
        {'name': 'Sun', 'sign': signs[(lagnaNum + 1) % 12], 'degree': "14°22'", 'nakshatra': 'Rohini (2)', 'house': 3, 'status': 'Direct'},
        {'name': 'Moon', 'sign': signs[(lagnaNum + 2) % 12], 'degree': "08°41'", 'nakshatra': 'Pushya (1)', 'house': 4, 'status': 'Exalted'},
        {'name': 'Mars', 'sign': signs[(lagnaNum + 7) % 12], 'degree': "21°10'", 'nakshatra': 'Swati (4)', 'house': 9, 'status': 'Direct'},
        {'name': 'Mercury', 'sign': signs[(lagnaNum + 1) % 12], 'degree': "19°05'", 'nakshatra': 'Mrigashira (1)', 'house': 3, 'status': 'Combust'},
        {'name': 'Jupiter', 'sign': signs[(lagnaNum + 3) % 12], 'degree': "04°55'", 'nakshatra': 'Punarvasu (3)', 'house': 5, 'status': 'Benefic'},
        {'name': 'Venus', 'sign': signs[lagnaNum % 12], 'degree': "26°12'", 'nakshatra': 'Krittika (4)', 'house': 2, 'status': 'Own Sign'},
        {'name': 'Saturn', 'sign': signs[(lagnaNum + 8) % 12], 'degree': "11°37'", 'nakshatra': 'Shravana (2)', 'house': 10, 'status': 'Retrograde'},
        {'name': 'Rahu', 'sign': signs[(lagnaNum + 5) % 12], 'degree': "17°19'", 'nakshatra': 'Hasta (3)', 'house': 7, 'status': 'Mean'},
        {'name': 'Ketu', 'sign': signs[(lagnaNum + 11) % 12], 'degree': "17°19'", 'nakshatra': 'Revati (1)', 'house': 12, 'status': 'Mean'},
      ],
      dashas: const [
        {'planet': 'Jupiter (Guru) Mahadasha', 'period': '2021 – 2037', 'active': true, 'summary': 'Antardasha: Saturn (2025 – 2028) • Steady career growth & wisdom.'},
        {'planet': 'Saturn (Shani) Mahadasha', 'period': '2037 – 2056', 'active': false, 'summary': 'Long-term consolidation & disciplined leadership.'},
        {'planet': 'Mercury (Budha) Mahadasha', 'period': '2056 – 2073', 'active': false, 'summary': 'Advisory work, recognition, and commerce.'},
      ],
    );
  }

  static final List<BlogPost> blogs = [
    const BlogPost(
      id: 1,
      title: 'This Should Be Your Ideal Job As Per Tarot & Planetary Houses',
      excerpt: 'Get started today and explore the celestial wisdom that awaits your career.',
      author: 'Rhea Kapoor',
      views: 1230,
      readMins: 4,
      category: 'Career & Tarot',
      date: '26 Dec 2026',
      sections: [
        {'heading': 'How the 10th House & Tarot Guide Your Career', 'body': 'In Vedic astrology, the 10th house (Karma Bhava) governs authority, profession, and public recognition.'},
        {'heading': 'Practical Timing Tip', 'body': 'Use Abhijit Muhurat (midday) for sending final acceptance letters or launching new ventures.'},
      ],
    ),
    const BlogPost(
      id: 2,
      title: 'Understanding Shani Sade Sati Without Fear: Phases & Remedies',
      excerpt: 'Rising, Peak, and Setting phases explained with practical karma-oriented guidance.',
      author: 'Acharya Raghavendra',
      views: 940,
      readMins: 5,
      category: 'Vedic Jyotish',
      date: '23 Dec 2026',
      sections: [
        {'heading': 'What Sade Sati Actually Measures', 'body': 'Saturn transits the 12th, 1st, and 2nd houses from your natal Moon sign to refine discipline and priorities.'},
      ],
    ),
  ];

  static final List<MallItem> mallItems = [
    const MallItem(id: 1, title: 'Theta Healing & Aura Cleansing', category: 'Healing', subtitle: '1-on-1 energy balancing session for mental peace & focus', price: 499, originalPrice: 799, durationOrSpec: '30 Mins Live', badge: 'Popular'),
    const MallItem(id: 2, title: 'Maha Rudrabhishek Pooja', category: 'Pooja', subtitle: 'Performed in Kashi with personalized Sankalpa', price: 1100, originalPrice: 1500, durationOrSpec: 'Includes Prasad', badge: 'Auspicious'),
    const MallItem(id: 3, title: 'Navagraha Shanti & Dosha Nivaran', category: 'Pooja', subtitle: 'Vedic mantra jaap to harmonize Saturn, Rahu & Mangal', price: 1499, originalPrice: 2100, durationOrSpec: '2 Hrs Sankalpa'),
    const MallItem(id: 4, title: 'Energized Shree Yantra (Panchdhatu)', category: 'Yantra', subtitle: 'Abhimantrit by Varanasi Acharyas for home altar', price: 899, originalPrice: 1299, durationOrSpec: 'Lab Certified'),
    const MallItem(id: 5, title: '5 Mukhi Nepal Rudraksha Mala', category: 'Gemstone', subtitle: 'Lab-tested sacred bead for calm meditation', price: 699, originalPrice: 999, durationOrSpec: 'X-Ray Certified'),
  ];

  static const walletPacks = [
    {'amount': 50, 'extra': 0, 'bonus': 0},
    {'amount': 100, 'extra': 0, 'bonus': 0},
    {'amount': 200, 'extra': 10, 'bonus': 20},
    {'amount': 500, 'extra': 15, 'bonus': 75},
    {'amount': 1000, 'extra': 20, 'bonus': 200},
    {'amount': 2000, 'extra': 20, 'bonus': 400},
    {'amount': 3000, 'extra': 20, 'bonus': 600},
    {'amount': 5000, 'extra': 25, 'bonus': 1250},
  ];
}
