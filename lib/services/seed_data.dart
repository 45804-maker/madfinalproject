import 'package:flutter/material.dart';
import '../models/alert_item.dart';
import '../models/assignment.dart';
import '../models/course.dart';
import '../models/pupil.dart';
import '../models/surah.dart';
import '../theme/app_theme.dart';

/// Provides initial academic records and curated offline Quran Surahs.
class SeedData {
  SeedData._();

  static List<Course> defaultCourses() => [
        Course(
          id: 'crs_noorani_qaida',
          title: 'Noorani Qaida',
          teacher: 'Teacher Usman',
          category: 'Foundation',
          students: 24,
          color1Value: AppColors.primaryGreen.toARGB32(),
          color2Value: AppColors.lightGreen.toARGB32(),
          iconCodePoint: Icons.auto_stories.codePoint,
          lessons: [
            Lesson(
              id: 'les_nq_1',
              title: 'Lesson 1: Huroof Mufradat',
              type: LessonType.lecture,
              durationMinutes: 15,
              notes:
                  'Single Arabic letters: learn the exact shape and articulation sound of all 29 letters.',
              done: true,
            ),
            Lesson(
              id: 'les_nq_2',
              title: 'Lesson 2: Huroof Murakkabat',
              type: LessonType.pdf,
              durationMinutes: 20,
              notes:
                  'Joined letters: identify how letters change form at the beginning, middle, and end of words.',
            ),
            Lesson(
              id: 'les_nq_3',
              title: 'Lesson 3: Harakat (Short Vowels)',
              type: LessonType.lecture,
              durationMinutes: 18,
              notes:
                  'Fatha, Kasra, and Damma: master the three primary short vowel markings without stretching.',
            ),
          ],
          pages: const [
            BookPageContent(
              heading: 'Huroof Mufradat',
              arabicText: 'ا ب ت ث ج ح خ د ذ ر ز',
              explanation:
                  'Arabic consists of 29 letters. Practise recognizing each letter individually before joining them into words.',
            ),
            BookPageContent(
              heading: 'Harakat',
              arabicText: 'بَ  بِ  بُ',
              explanation:
                  'Fatha gives an "a" sound, Kasra gives an "i" sound, and Damma gives a "u" sound.',
            ),
            BookPageContent(
              heading: 'Tanween',
              arabicText: 'بً  بٍ  بٌ',
              explanation:
                  'Tanween is a doubled short vowel that adds a clear "n" sound at the end of a noun.',
            ),
            BookPageContent(
              heading: 'Sukoon',
              arabicText: 'اَبْ  اِبْ  اُبْ',
              explanation:
                  'Sukoon indicates a consonant has no vowel. Join the preceding voweled letter smoothly onto it.',
            ),
          ],
        ),
        Course(
          id: 'crs_tajweed_basics',
          title: 'Tajweed Basics',
          teacher: 'Teacher Asim',
          category: 'Tajweed',
          students: 18,
          color1Value: 0xFF1E3A8A,
          color2Value: 0xFF3B82F6,
          iconCodePoint: Icons.record_voice_over.codePoint,
          lessons: [
            Lesson(
              id: 'les_tb_1',
              title: 'Makharij al-Huroof',
              type: LessonType.lecture,
              durationMinutes: 25,
              notes:
                  'Makharij are the anatomical points of articulation for every Arabic letter.',
            ),
            Lesson(
              id: 'les_tb_2',
              title: 'Rules of Noon Sakinah & Tanween',
              type: LessonType.pdf,
              durationMinutes: 30,
              notes:
                  'Four core rules: Izhar, Idgham, Iqlab, and Ikhfa depending on the following letter.',
            ),
            Lesson(
              id: 'les_tb_3',
              title: 'Madd and Elongation Counts',
              type: LessonType.reading,
              durationMinutes: 20,
              notes:
                  'Madd means natural or secondary elongation. Natural Madd (Madd Tabeei) is held for 2 counts.',
            ),
          ],
          pages: const [
            BookPageContent(
              heading: 'Makharij (Throat Letters)',
              arabicText: 'ء ه ع ح غ خ',
              explanation:
                  'The throat contains three articulation zones: deepest (Hamza, Ha), middle (Ayn, Haa), and upper throat (Ghayn, Khaa).',
            ),
            BookPageContent(
              heading: 'Noon Sakinah Rules',
              arabicText: 'إِظْهَار  إِدْغَام  إِقْلَاب  إِخْفَاء',
              explanation:
                  'Izhar (clear), Idgham (merge), Iqlab (convert to Meem), and Ikhfa (conceal with nasalization).',
            ),
            BookPageContent(
              heading: 'Madd Tabeei',
              arabicText: 'قَالَ  قِيلَ  يَقُولُ',
              explanation:
                  'Natural Madd occurs with Alif after Fatha, Ya Sakinah after Kasra, and Waw Sakinah after Damma.',
            ),
            BookPageContent(
              heading: 'Qalqalah',
              arabicText: 'ق ط ب ج د',
              explanation:
                  'These five letters produce a gentle echoing bounce when they carry a Sukoon.',
            ),
          ],
        ),
        Course(
          id: 'crs_surah_hifz',
          title: 'Surah Memorization',
          teacher: 'Teacher Ayesha',
          category: 'Hifz',
          students: 12,
          color1Value: 0xFF7C2D12,
          color2Value: 0xFFEA580C,
          iconCodePoint: Icons.bookmark.codePoint,
          lessons: [
            Lesson(
              id: 'les_sh_1',
              title: 'Surah Al-Fatiha (The Opening)',
              type: LessonType.lecture,
              durationMinutes: 20,
              notes:
                  'Learn Surah Al-Fatiha verse by verse with proper pauses and Tajweed.',
            ),
            Lesson(
              id: 'les_sh_2',
              title: 'Surah Al-Ikhlas & Al-Mu’awwidhat',
              type: LessonType.lecture,
              durationMinutes: 15,
              notes:
                  'Memorize Surah Al-Ikhlas, Al-Falaq, and An-Nas with daily revision.',
            ),
          ],
          pages: const [
            BookPageContent(
              heading: 'Surah Al-Fatiha',
              arabicText: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
              explanation:
                  'The opening chapter of the Noble Quran contains 7 verses recited in every unit of daily prayer.',
            ),
            BookPageContent(
              heading: 'Surah Al-Ikhlas',
              arabicText: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
              explanation:
                  'A concise 4-verse chapter affirming the pure Oneness of Allah.',
            ),
            BookPageContent(
              heading: 'Revision Method',
              arabicText: '',
              explanation:
                  'Listen to a qualified Qari, repeat each ayah 10 times, connect verses together, and recite in Salah.',
            ),
          ],
        ),
      ];

  static List<Pupil> defaultPupils() => [
        Pupil(
          id: 'pup_1',
          name: 'Fatima Noor',
          email: 'fatima.noor@gmail.com',
          presentSessions: 19,
          totalSessions: 20,
          progress: 0.85,
          remarks: 'Strong Tajweed accuracy and timely submissions.',
        ),
        Pupil(
          id: 'pup_2',
          name: 'Bilal Hussain',
          email: 'bilal.hussain@gmail.com',
          presentSessions: 14,
          totalSessions: 20,
          progress: 0.45,
          remarks: 'Needs extra practice on Noon Sakinah rules.',
        ),
        Pupil(
          id: 'pup_3',
          name: 'Maryam Ali',
          email: 'maryam.ali@gmail.com',
          presentSessions: 17,
          totalSessions: 20,
          progress: 0.62,
          remarks: 'Good fluency in Surah memorization.',
        ),
        Pupil(
          id: 'pup_4',
          name: 'Hamza Tariq',
          email: 'hamza.tariq@gmail.com',
          presentSessions: 18,
          totalSessions: 20,
          progress: 0.72,
          remarks: 'Improving steadily in Makharij practice.',
        ),
      ];

  static List<Assignment> defaultAssignments() => [
        Assignment(
          id: 'asg_1',
          title: 'Recite Surah Al-Fatiha',
          course: 'Tajweed Basics',
          description:
              'Record or describe your recitation of all 7 verses focusing on Madd and clear throat letters.',
          dueDate: '25/12/2026',
          submissions: [
            Submission(
              id: 'sub_1',
              student: 'Fatima Noor',
              email: 'fatima.noor@gmail.com',
              note: 'Practised all 7 verses with 2-count Madd.',
              attachmentName: 'fatiha_recitation.m4a',
              marks: 92,
              feedback: 'Mashallah, accurate pronunciation and calm pace!',
              gradedAt: DateTime.now().subtract(const Duration(days: 1)),
            ),
            Submission(
              id: 'sub_2',
              student: 'Bilal Hussain',
              email: 'bilal.hussain@gmail.com',
              note: 'Completed practice session and ready for review.',
              attachmentName: 'bilal_fatiha.m4a',
            ),
          ],
        ),
        Assignment(
          id: 'asg_2',
          title: 'Write Huroof Mufradat Chart',
          course: 'Noorani Qaida',
          description:
              'Practice writing and identifying the 29 standalone Arabic letters.',
          dueDate: '28/12/2026',
          submissions: [],
        ),
        Assignment(
          id: 'asg_3',
          title: 'Memorize Surah Al-Ikhlas',
          course: 'Surah Memorization',
          description:
              'Memorize all 4 verses with Qalqalah on the ending letters.',
          dueDate: '02/01/2027',
          submissions: [],
        ),
      ];

  static List<AlertItem> defaultAlerts() => [
        AlertItem(
          id: 'al_1',
          title: 'New Batch Starting Soon',
          message:
              'Enrolment for the weekend Tajweed & Makharij revision batch is now open.',
          category: 'announcement',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        AlertItem(
          id: 'al_2',
          title: 'Assignment Reminder',
          message:
              'Recite Surah Al-Fatiha and Write Huroof Mufradat Chart are active in Tasks.',
          category: 'assignment',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        AlertItem(
          id: 'al_3',
          title: 'Quran Explorer Ready',
          message:
              'Browse all 114 Surahs online or offline in the Quran tab and save study notes.',
          category: 'lecture',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ];

  /// Built-in offline fallback Surahs when network is unreachable and cache is empty.
  static List<SurahSummary> fallbackSurahSummaries() => const [
        SurahSummary(
          number: 1,
          arabicName: 'سُورَةُ ٱلْفَاتِحَةِ',
          englishName: 'Al-Faatiha',
          englishTranslation: 'The Opening',
          numberOfAyahs: 7,
          revelationType: 'Meccan',
        ),
        SurahSummary(
          number: 103,
          arabicName: 'سُورَةُ العَصْرِ',
          englishName: 'Al-Asr',
          englishTranslation: 'The Declining Day',
          numberOfAyahs: 3,
          revelationType: 'Meccan',
        ),
        SurahSummary(
          number: 108,
          arabicName: 'سُورَةُ الكَوْثَرِ',
          englishName: 'Al-Kawthar',
          englishTranslation: 'Abundance',
          numberOfAyahs: 3,
          revelationType: 'Meccan',
        ),
        SurahSummary(
          number: 112,
          arabicName: 'سُورَةُ الإِخْلَاصِ',
          englishName: 'Al-Ikhlaas',
          englishTranslation: 'Sincerity',
          numberOfAyahs: 4,
          revelationType: 'Meccan',
        ),
        SurahSummary(
          number: 113,
          arabicName: 'سُورَةُ الفَلَقِ',
          englishName: 'Al-Falaq',
          englishTranslation: 'The Dawn',
          numberOfAyahs: 5,
          revelationType: 'Meccan',
        ),
        SurahSummary(
          number: 114,
          arabicName: 'سُورَةُ النَّاسِ',
          englishName: 'An-Naas',
          englishTranslation: 'Mankind',
          numberOfAyahs: 6,
          revelationType: 'Meccan',
        ),
      ];

  static SurahDetail fallbackSurahDetail(SurahSummary summary) {
    final map = <int, List<AyahItem>>{
      1: const [
        AyahItem(
          numberInSurah: 1,
          arabicText: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          englishTranslation:
              'In the name of God, the Most Gracious, the Dispenser of Grace.',
        ),
        AyahItem(
          numberInSurah: 2,
          arabicText: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
          englishTranslation: 'All praise is due to God alone, the Sustainer of all the worlds,',
        ),
        AyahItem(
          numberInSurah: 3,
          arabicText: 'الرَّحْمَٰنِ الرَّحِيمِ',
          englishTranslation: 'the Most Gracious, the Dispenser of Grace,',
        ),
        AyahItem(
          numberInSurah: 4,
          arabicText: 'مَالِكِ يَوْمِ الدِّينِ',
          englishTranslation: 'Lord of the Day of Judgment!',
        ),
        AyahItem(
          numberInSurah: 5,
          arabicText: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
          englishTranslation: 'Thee alone do we worship; and unto Thee alone do we turn for aid.',
        ),
        AyahItem(
          numberInSurah: 6,
          arabicText: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
          englishTranslation: 'Guide us the straight way,',
        ),
        AyahItem(
          numberInSurah: 7,
          arabicText: 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
          englishTranslation:
              'the way of those upon whom Thou hast bestowed Thy blessings, not of those who have been condemned, nor of those who go astray.',
        ),
      ],
      103: const [
        AyahItem(
          numberInSurah: 1,
          arabicText: 'وَالْعَصْرِ',
          englishTranslation: 'Consider the flight of time!',
        ),
        AyahItem(
          numberInSurah: 2,
          arabicText: 'إِنَّ الْإِنسَانَ لَفِي خُسْرٍ',
          englishTranslation: 'Verily, man is bound to lose himself,',
        ),
        AyahItem(
          numberInSurah: 3,
          arabicText: 'إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ',
          englishTranslation:
              'unless he be of those who attain to faith, and do good works, and enjoin upon one another the keeping to truth, and enjoin upon one another patience in adversity.',
        ),
      ],
      108: const [
        AyahItem(
          numberInSurah: 1,
          arabicText: 'إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ',
          englishTranslation: 'Behold, We have bestowed upon thee good in abundance:',
        ),
        AyahItem(
          numberInSurah: 2,
          arabicText: 'فَصَلِّ لِرَبِّكَ وَانْحَرْ',
          englishTranslation: 'hence, pray unto thy Sustainer alone, and sacrifice unto Him alone.',
        ),
        AyahItem(
          numberInSurah: 3,
          arabicText: 'إِنَّ شَانِئَكَ هُوَ الْأَبْتَرُ',
          englishTranslation: 'Verily, he that hates thee has indeed been cut off from all that is good!',
        ),
      ],
      112: const [
        AyahItem(
          numberInSurah: 1,
          arabicText: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
          englishTranslation: 'Say: "He is the One God:',
        ),
        AyahItem(
          numberInSurah: 2,
          arabicText: 'اللَّهُ الصَّمَدُ',
          englishTranslation: 'God the Eternal, the Uncaused Cause of All Being.',
        ),
        AyahItem(
          numberInSurah: 3,
          arabicText: 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
          englishTranslation: 'He begets not, and neither is He begotten;',
        ),
        AyahItem(
          numberInSurah: 4,
          arabicText: 'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
          englishTranslation: 'and there is nothing that could be compared with Him."',
        ),
      ],
      113: const [
        AyahItem(
          numberInSurah: 1,
          arabicText: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
          englishTranslation: 'Say: "I seek refuge with the Sustainer of the rising dawn,',
        ),
        AyahItem(
          numberInSurah: 2,
          arabicText: 'مِن شَرِّ مَا خَلَقَ',
          englishTranslation: 'from the evil of aught that He has created,',
        ),
        AyahItem(
          numberInSurah: 3,
          arabicText: 'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ',
          englishTranslation: 'and from the evil of the black darkness whenever it descends,',
        ),
        AyahItem(
          numberInSurah: 4,
          arabicText: 'وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ',
          englishTranslation: 'and from the evil of all human beings bent on occult endeavors,',
        ),
        AyahItem(
          numberInSurah: 5,
          arabicText: 'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
          englishTranslation: 'and from the evil of the envious when he envies."',
        ),
      ],
      114: const [
        AyahItem(
          numberInSurah: 1,
          arabicText: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
          englishTranslation: 'Say: "I seek refuge with the Sustainer of men,',
        ),
        AyahItem(
          numberInSurah: 2,
          arabicText: 'مَلِكِ النَّاسِ',
          englishTranslation: 'the Sovereign of men,',
        ),
        AyahItem(
          numberInSurah: 3,
          arabicText: 'إِلَٰهِ النَّاسِ',
          englishTranslation: 'the God of men,',
        ),
        AyahItem(
          numberInSurah: 4,
          arabicText: 'مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ',
          englishTranslation: 'from the evil of the whispering, elusive tempter',
        ),
        AyahItem(
          numberInSurah: 5,
          arabicText: 'الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ',
          englishTranslation: 'who whispers in the hearts of men',
        ),
        AyahItem(
          numberInSurah: 6,
          arabicText: 'مِنَ الْجِنَّةِ وَالنَّاسِ',
          englishTranslation: 'from all temptation to evil by invisible forces as well as men."',
        ),
      ],
    };

    return SurahDetail(
      summary: summary,
      ayahs: map[summary.number] ?? const [],
      fromCacheOrOffline: true,
    );
  }
}
