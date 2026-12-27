<?php

namespace App\Services;

class VedicAstroService
{
    public static function buildKundliChart(string $name, string $dob, string $tob): array
    {
        $str = $dob.$tob.$name;
        $seed = 0;
        for ($i = 0; $i < strlen($str); $i++) {
            $seed += ord($str[$i]);
        }

        $signs = ['Aries', 'Taurus', 'Gemini', 'Cancer', 'Leo', 'Virgo', 'Libra', 'Scorpio', 'Sagittarius', 'Capricorn', 'Aquarius', 'Pisces'];
        $nakshatras = ['Rohini', 'Ashwini', 'Pushya', 'Swati', 'Anuradha', 'Revati'];
        $lagnaNum = ($seed % 12) + 1;

        $planetPlacement = [
            1 => ['As'],
            2 => ['Ve'],
            3 => ['Me', 'Su'],
            4 => ['Mo'],
            5 => ['Ju'],
            6 => [],
            7 => ['Ra'],
            8 => [],
            9 => ['Ma'],
            10 => ['Sa'],
            11 => [],
            12 => ['Ke'],
        ];

        $lagnaHouses = [];
        for ($idx = 0; $idx < 12; $idx++) {
            $house = $idx + 1;
            $signNumber = (($lagnaNum - 1 + $idx) % 12) + 1;
            $rotatedHouse = (($house + ($seed % 3)) % 12) + 1;
            $lagnaHouses[] = [
                'house' => $house,
                'signNumber' => $signNumber,
                'planets' => $house === 1 ? ['As'] : ($planetPlacement[$rotatedHouse] ?? []),
            ];
        }

        $navamsaStart = (($lagnaNum + 4) % 12) + 1;
        $d9Map = [
            1 => ['As', 'Ju'],
            2 => ['Mo'],
            4 => ['Su'],
            5 => ['Ve', 'Me'],
            7 => ['Sa'],
            9 => ['Ma'],
            10 => ['Ra'],
            ($seed % 2 === 0 ? 11 : 12) => ['Ke'],
        ];

        $navamsaHouses = [];
        for ($idx = 0; $idx < 12; $idx++) {
            $house = $idx + 1;
            $signNumber = (($navamsaStart - 1 + $idx) % 12) + 1;
            $navamsaHouses[] = [
                'house' => $house,
                'signNumber' => $signNumber,
                'planets' => $d9Map[$house] ?? [],
            ];
        }

        $planets = [
            ['name' => 'Sun', 'sanskrit' => 'Surya', 'sign' => $signs[($lagnaNum + 1) % 12], 'degree' => "14°22'", 'nakshatra' => 'Rohini (2)', 'house' => 3, 'status' => 'Direct'],
            ['name' => 'Moon', 'sanskrit' => 'Chandra', 'sign' => $signs[($lagnaNum + 2) % 12], 'degree' => "08°41'", 'nakshatra' => 'Pushya (1)', 'house' => 4, 'status' => 'Exalted'],
            ['name' => 'Mars', 'sanskrit' => 'Mangal', 'sign' => $signs[($lagnaNum + 7) % 12], 'degree' => "21°10'", 'nakshatra' => 'Swati (4)', 'house' => 9, 'status' => 'Direct'],
            ['name' => 'Mercury', 'sanskrit' => 'Budha', 'sign' => $signs[($lagnaNum + 1) % 12], 'degree' => "19°05'", 'nakshatra' => 'Mrigashira (1)', 'house' => 3, 'status' => 'Combust'],
            ['name' => 'Jupiter', 'sanskrit' => 'Guru', 'sign' => $signs[($lagnaNum + 3) % 12], 'degree' => "04°55'", 'nakshatra' => 'Punarvasu (3)', 'house' => 5, 'status' => 'Benefic'],
            ['name' => 'Venus', 'sanskrit' => 'Shukra', 'sign' => $signs[$lagnaNum % 12], 'degree' => "26°12'", 'nakshatra' => 'Krittika (4)', 'house' => 2, 'status' => 'Own Sign'],
            ['name' => 'Saturn', 'sanskrit' => 'Shani', 'sign' => $signs[($lagnaNum + 8) % 12], 'degree' => "11°37'", 'nakshatra' => 'Shravana (2)', 'house' => 10, 'status' => 'Retrograde'],
            ['name' => 'Rahu', 'sanskrit' => 'Rahu', 'sign' => $signs[($lagnaNum + 5) % 12], 'degree' => "17°19'", 'nakshatra' => 'Hasta (3)', 'house' => 7, 'status' => 'Mean'],
            ['name' => 'Ketu', 'sanskrit' => 'Ketu', 'sign' => $signs[($lagnaNum + 11) % 12], 'degree' => "17°19'", 'nakshatra' => 'Revati (1)', 'house' => 12, 'status' => 'Mean'],
        ];

        $dashas = [
            ['planet' => 'Jupiter (Guru) Mahadasha', 'period' => '2021 – 2037', 'active' => true, 'summary' => 'Antardasha: Saturn (2025 – 2028) • Steady career growth, real estate & spiritual wisdom.'],
            ['planet' => 'Saturn (Shani) Mahadasha', 'period' => '2037 – 2056', 'active' => false, 'summary' => 'Long-term consolidation, authority, and disciplined leadership.'],
            ['planet' => 'Mercury (Budha) Mahadasha', 'period' => '2056 – 2073', 'active' => false, 'summary' => 'Advisory work, intellectual recognition, and commerce.'],
        ];

        return [
            'lagna_sign' => $signs[$lagnaNum - 1],
            'moon_sign' => $signs[($lagnaNum + 2) % 12],
            'nakshatra' => $nakshatras[$seed % count($nakshatras)],
            'lagna_houses' => $lagnaHouses,
            'navamsa_houses' => $navamsaHouses,
            'planets' => $planets,
            'dashas' => $dashas,
        ];
    }

    public static function calculateGunMilan(string $boyName, string $boyDob, string $girlName, string $girlDob): array
    {
        $str = $boyName.$girlName.$boyDob.$girlDob;
        $seed = 0;
        for ($i = 0; $i < strlen($str); $i++) {
            $seed += ord($str[$i]);
        }
        $nadiGot = ($seed % 2 === 0) ? 8 : 4;
        $kootas = [
            ['name' => 'Varna', 'max' => 1, 'got' => 1, 'meaning' => 'Spiritual & ego alignment'],
            ['name' => 'Vashya', 'max' => 2, 'got' => 2, 'meaning' => 'Mutual warmth & attraction'],
            ['name' => 'Tara', 'max' => 3, 'got' => 3, 'meaning' => 'Health & shared fortune'],
            ['name' => 'Yoni', 'max' => 4, 'got' => 3, 'meaning' => 'Intimacy & temperament'],
            ['name' => 'Graha Maitri', 'max' => 5, 'got' => 4, 'meaning' => 'Mental & friendship harmony'],
            ['name' => 'Gana', 'max' => 6, 'got' => 5, 'meaning' => 'Daily lifestyle compatibility'],
            ['name' => 'Bhakoot', 'max' => 7, 'got' => 6, 'meaning' => 'Family prosperity & longevity'],
            ['name' => 'Nadi', 'max' => 8, 'got' => $nadiGot, 'meaning' => 'Progeny & vitality harmony'],
        ];
        $total = array_sum(array_column($kootas, 'got'));

        return [
            'score' => $total,
            'max_score' => 36,
            'verdict' => $total >= 24 ? 'HIGHLY AUSPICIOUS MATCH' : 'GOOD COMPATIBILITY',
            'manglik_note' => 'No Manglik Dosha Conflict',
            'kootas' => $kootas,
        ];
    }

    public static function todayPanchang(): array
    {
        return [
            'date_label' => 'Sunday, 27 Dec 2026',
            'vikram_samvat' => 'Vikram Samvat 2083 • Pausha Shukla Paksha',
            'tithi' => 'Shukla Ashtami (till 07:42 PM)',
            'nakshatra' => 'Uttara Bhadrapada',
            'yoga' => 'Variyan Yoga',
            'karana' => 'Vishti Karana',
            'sunrise' => '07:11 AM',
            'sunset' => '05:32 PM',
            'rahu_kaal' => '04:14 PM – 05:32 PM',
            'abhijit_muhurat' => '12:01 PM – 12:43 PM',
        ];
    }

    public static function horoscopes(): array
    {
        return [
            ['id' => 'aries', 'name' => 'Aries', 'sanskrit' => 'Mesha', 'dates' => 'Mar 21 – Apr 19', 'ruler' => 'Mars (Mangal)', 'lucky_color' => 'Saffron Orange', 'lucky_number' => 9, 'daily' => 'Moon transits your auspicious 9th house today. Bold initiatives at work gain senior approval.', 'scores' => ['love' => 84, 'career' => 91, 'health' => 86, 'finance' => 79]],
            ['id' => 'taurus', 'name' => 'Taurus', 'sanskrit' => 'Vrishabha', 'dates' => 'Apr 20 – May 20', 'ruler' => 'Venus (Shukra)', 'lucky_color' => 'Ivory White', 'lucky_number' => 6, 'daily' => 'Venus strengthens creative diplomacy and financial clarity.', 'scores' => ['love' => 90, 'career' => 82, 'health' => 88, 'finance' => 92]],
            ['id' => 'gemini', 'name' => 'Gemini', 'sanskrit' => 'Mithuna', 'dates' => 'May 21 – Jun 20', 'ruler' => 'Mercury (Budha)', 'lucky_color' => 'Emerald Green', 'lucky_number' => 5, 'daily' => 'Budha sharpens your communication and negotiation skills.', 'scores' => ['love' => 80, 'career' => 89, 'health' => 81, 'finance' => 83]],
            ['id' => 'cancer', 'name' => 'Cancer', 'sanskrit' => 'Karka', 'dates' => 'Jun 21 – Jul 22', 'ruler' => 'Moon (Chandra)', 'lucky_color' => 'Pearl Cream', 'lucky_number' => 2, 'daily' => 'Emotional intuition is remarkably sharp today.', 'scores' => ['love' => 88, 'career' => 78, 'health' => 85, 'finance' => 80]],
            ['id' => 'leo', 'name' => 'Leo', 'sanskrit' => 'Simha', 'dates' => 'Jul 23 – Aug 22', 'ruler' => 'Sun (Surya)', 'lucky_color' => 'Amber Gold', 'lucky_number' => 1, 'daily' => 'Surya illuminates your leadership aura. Recognition arrives in a team setting.', 'scores' => ['love' => 83, 'career' => 94, 'health' => 87, 'finance' => 85]],
            ['id' => 'virgo', 'name' => 'Virgo', 'sanskrit' => 'Kanya', 'dates' => 'Aug 23 – Sep 22', 'ruler' => 'Mercury (Budha)', 'lucky_color' => 'Warm Olive', 'lucky_number' => 5, 'daily' => 'Precision and discipline reward you today.', 'scores' => ['love' => 79, 'career' => 90, 'health' => 91, 'finance' => 86]],
            ['id' => 'libra', 'name' => 'Libra', 'sanskrit' => 'Tula', 'dates' => 'Sep 23 – Oct 22', 'ruler' => 'Venus (Shukra)', 'lucky_color' => 'Rose Quartz', 'lucky_number' => 6, 'daily' => 'Harmony returns to close partnerships.', 'scores' => ['love' => 92, 'career' => 83, 'health' => 84, 'finance' => 81]],
            ['id' => 'scorpio', 'name' => 'Scorpio', 'sanskrit' => 'Vrishchika', 'dates' => 'Oct 23 – Nov 21', 'ruler' => 'Mars (Mangal)', 'lucky_color' => 'Deep Vermilion', 'lucky_number' => 9, 'daily' => 'Deep focus uncovers a hidden opportunity at work.', 'scores' => ['love' => 85, 'career' => 88, 'health' => 80, 'finance' => 87]],
            ['id' => 'sagittarius', 'name' => 'Sagittarius', 'sanskrit' => 'Dhanu', 'dates' => 'Nov 22 – Dec 21', 'ruler' => 'Jupiter (Guru)', 'lucky_color' => 'Turmeric Yellow', 'lucky_number' => 3, 'daily' => 'Guru’s grace brings optimism, mentorship, and auspicious travel news.', 'scores' => ['love' => 87, 'career' => 89, 'health' => 88, 'finance' => 90]],
            ['id' => 'capricorn', 'name' => 'Capricorn', 'sanskrit' => 'Makara', 'dates' => 'Dec 22 – Jan 19', 'ruler' => 'Saturn (Shani)', 'lucky_color' => 'Slate Navy', 'lucky_number' => 8, 'daily' => 'Shani rewards quiet consistency today.', 'scores' => ['love' => 78, 'career' => 93, 'health' => 82, 'finance' => 89]],
            ['id' => 'aquarius', 'name' => 'Aquarius', 'sanskrit' => 'Kumbha', 'dates' => 'Jan 20 – Feb 18', 'ruler' => 'Saturn (Shani)', 'lucky_color' => 'Sky Indigo', 'lucky_number' => 8, 'daily' => 'Original ideas spark enthusiasm in group discussions.', 'scores' => ['love' => 82, 'career' => 87, 'health' => 83, 'finance' => 85]],
            ['id' => 'pisces', 'name' => 'Pisces', 'sanskrit' => 'Meena', 'dates' => 'Feb 19 – Mar 20', 'ruler' => 'Jupiter (Guru)', 'lucky_color' => 'Saffron Gold', 'lucky_number' => 3, 'daily' => 'Compassion and intuition guide every interaction.', 'scores' => ['love' => 91, 'career' => 84, 'health' => 86, 'finance' => 82]],
        ];
    }
}
