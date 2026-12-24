// Generated from the sources listed in each guide. Arabic text is copied from
// them by script, never typed by hand. Not yet reviewed by a PAI teacher.
// ignore_for_file: lines_longer_than_80_chars

import '../domain/guide.dart';

const worshipGuides = <Guide>[
  Guide(
    id: "salat",
    title: "Panduan Salat",
    subtitle: "Syarat, rukun, bacaan, dan jenis salat",
    sections: [
      GuideSection(
        title: "Pengantar",
        items: [
          GuideItem(
            title: "Apa itu salat",
            text: "Salat adalah ibadah berupa ucapan dan perbuatan yang diawali dengan takbir dan diakhiri dengan salam. Caranya mengikuti contoh Nabi shallallahu ‘alaihi wa sallam.",
            arabic: "وَصَلُّوا كَمَا رَأَيْتُمُونِي أُصَلِّي",
            latin: "Wa shallū kamā ra-aitumūnī ushallī",
            meaning:
                "“Dan salatlah kalian sebagaimana kalian melihat aku salat.”",
            source: "HR. Al-Bukhari no. 631",
          ),
        ],
      ),
      GuideSection(
        title: "Syarat sah",
        items: [
          GuideItem(
            title: "Sebelum salat pastikan",
            text: "1. Beragama Islam dan berakal.\n2. Suci dari hadas (wudhu, mandi, atau tayamum); perempuan tidak sedang haid atau nifas.\n3. Badan, pakaian, dan tempat suci dari najis.\n4. Sudah masuk waktunya.\n5. Menutup aurat.\n6. Menghadap kiblat.",
          ),
        ],
      ),
      GuideSection(
        title: "Rukun",
        items: [
          GuideItem(
            title: "Bagian pokok salat",
            text: "Niat, berdiri bagi yang mampu, takbiratul ihram, membaca Al-Fatihah, rukuk, i‘tidal, dua sujud, duduk di antaranya, tasyahud akhir, salawat, salam, serta dikerjakan tenang (tuma’ninah) dan berurutan.",
          ),
        ],
      ),
      GuideSection(
        title: "Tata cara langkah demi langkah",
        items: [
          GuideItem(
            title: "1. Berdiri dan berniat",
            text: "Berdiri menghadap kiblat dengan niat ikhlas karena Allah. Niat ada di dalam hati; Tarjih tidak menuntunkan melafalkan “ushalli”.",
            arabic: "إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ",
            latin: "Innamal a‘mālu bin-niyyāt",
            meaning: "“Sesungguhnya amal itu bergantung pada niat.”",
            source: "HR. Al-Bukhari no. 1",
          ),
          GuideItem(
            title: "2. Takbiratul ihram",
            text: "Angkat kedua tangan sejajar bahu seraya mengucapkan “Allāhu akbar” (Allah Mahabesar), lalu letakkan tangan kanan di atas tangan kiri di dada.",
            source: "HPT, Kitab Salat",
          ),
          GuideItem(
            title: "3. Doa iftitah",
            text: "Dibaca pada rakaat pertama. Boleh juga memakai bacaan lain yang diajarkan Nabi, misalnya “Wajjahtu wajhiya …”.",
            arabic: "اللَّهُمَّ بَاعِدْ بَيْنِي وَبَيْنَ خَطَايَاىَ كَمَا بَاعَدْتَ بَيْنَ الْمَشْرِقِ وَالْمَغْرِبِ، اللَّهُمَّ نَقِّنِي مِنَ الْخَطَايَا كَمَا يُنَقَّى الثَّوْبُ الأَبْيَضُ مِنَ الدَّنَسِ، اللَّهُمَّ اغْسِلْ خَطَايَاىَ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ",
            latin: "Allāhumma bā‘id bainī wa baina khathāyāya kamā bā‘adta bainal-masyriqi wal-maghrib. Allāhumma naqqinī minal-khathāyā kamā yunaqqats-tsaubul-abyadhu minad-danas. Allāhummaghsil khathāyāya bil-mā’i wats-tsalji wal-barad.",
            meaning: "“Ya Allah, jauhkanlah antara aku dan kesalahanku sebagaimana Engkau jauhkan timur dan barat. Ya Allah, bersihkanlah aku dari kesalahan seperti baju putih dibersihkan dari kotoran. Ya Allah, cucilah kesalahanku dengan air, salju, dan hujan es.”",
            source: "HR. Al-Bukhari no. 744",
          ),
          GuideItem(
            title: "4. Ta‘awwudz",
            text: "Mohon perlindungan kepada Allah sebelum membaca Al-Qur’an, pada setiap rakaat.",
            arabic: "أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ",
            latin: "A‘ūdzu billāhi minasy-syaithānir-rajīm",
            meaning: "“Aku berlindung kepada Allah dari setan yang terkutuk.”",
            source: "HR. Al-Bukhari no. 6115; QS. An-Nahl: 98",
          ),
          GuideItem(
            title: "5. Basmalah",
            arabic: "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ",
            latin: "Bismillāhir-rahmānir-rahīm",
            meaning: "“Dengan nama Allah Yang Maha Pengasih, Maha Penyayang.”",
            source: "QS. Al-Fatihah: 1",
          ),
          GuideItem(
            title: "6. Al-Fatihah",
            text: "Wajib pada setiap rakaat. Setelah selesai ucapkan “Āmīn”, lalu pada dua rakaat pertama baca surah atau ayat Al-Qur’an.",
            arabic: "ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ ۝ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ ۝ مَٰلِكِ يَوْمِ ٱلدِّينِ ۝ إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ ۝ ٱهْدِنَا ٱلصِّرَٰطَ ٱلْمُسْتَقِيمَ ۝ صِرَٰطَ ٱلَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ ٱلْمَغْضُوبِ عَلَيْهِمْ وَلَا ٱلضَّآلِّينَ",
            latin: "Alhamdu lillāhi rabbil-‘ālamīn. Ar-rahmānir-rahīm. Māliki yaumid-dīn. Iyyāka na‘budu wa iyyāka nasta‘īn. Ihdinash-shirāthal-mustaqīm. Shirāthal-ladzīna an‘amta ‘alaihim ghairil-maghdhūbi ‘alaihim wa ladh-dhāllīn.",
            meaning: "“Segala puji bagi Allah, Tuhan seluruh alam. Yang Maha Pengasih, Maha Penyayang. Pemilik hari pembalasan. Hanya kepada-Mu kami menyembah dan hanya kepada-Mu kami memohon pertolongan. Tunjukkanlah kami jalan yang lurus, jalan orang-orang yang telah Engkau beri nikmat, bukan jalan mereka yang dimurkai dan bukan pula mereka yang sesat.”",
            source: "QS. Al-Fatihah: 2–7",
          ),
          GuideItem(
            title: "7. Rukuk",
            text: "Takbir, lalu bungkuk dengan punggung lurus dan tangan memegang lutut.",
            arabic: "سُبْحَانَكَ اللَّهُمَّ رَبَّنَا وَبِحَمْدِكَ، اللَّهُمَّ اغْفِرْ لِي",
            latin: "Subhānakallāhumma rabbanā wa bihamdika, allāhummaghfir lī",
            meaning: "“Mahasuci Engkau ya Allah, Tuhan kami, dan dengan memuji-Mu. Ya Allah, ampunilah aku.”",
            source: "HR. Al-Bukhari no. 794",
          ),
          GuideItem(
            title: "Bacaan rukuk lain",
            arabic: "سُبْحَانَ رَبِّيَ الْعَظِيمِ",
            latin: "Subhāna rabbiyal-‘azhīm",
            meaning: "“Mahasuci Tuhanku Yang Mahaagung.”",
            source: "HR. Muslim no. 772",
          ),
          GuideItem(
            title: "8. I‘tidal",
            text: "Bangkit sambil mengangkat tangan seperti takbiratul ihram.",
            arabic: "سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ",
            latin: "Sami‘allāhu liman hamidah",
            meaning: "“Allah mendengar orang yang memuji-Nya.”",
            source: "HR. Al-Bukhari no. 689",
          ),
          GuideItem(
            title: "Setelah berdiri tegak",
            arabic: "رَبَّنَا وَلَكَ الْحَمْدُ، حَمْدًا كَثِيرًا طَيِّبًا مُبَارَكًا فِيهِ",
            latin: "Rabbanā wa lakal-hamdu, hamdan katsīran thayyiban mubārakan fīh",
            meaning: "“Ya Tuhan kami, bagi-Mu segala puji, pujian yang banyak, baik, dan diberkahi.”",
            source: "HR. Al-Bukhari no. 799",
          ),
          GuideItem(
            title: "9. Sujud",
            text: "Takbir, lalu sujud dengan tujuh anggota: dahi beserta hidung, dua telapak tangan, dua lutut, dan ujung kedua kaki. Bacaannya sama dengan rukuk, atau:",
            arabic: "سُبْحَانَ رَبِّيَ الأَعْلَى",
            latin: "Subhāna rabbiyal-a‘lā",
            meaning: "“Mahasuci Tuhanku Yang Mahatinggi.”",
            source: "HR. Muslim no. 772",
          ),
          GuideItem(
            title: "10. Duduk di antara dua sujud",
            text: "Takbir, duduk dengan tenang, lalu sujud kedua.",
            arabic: "اللَّهُمَّ اغْفِرْ لِي وَارْحَمْنِي وَاجْبُرْنِي وَاهْدِنِي وَارْزُقْنِي",
            latin: "Allāhummaghfir lī warhamnī wajburnī wahdinī warzuqnī",
            meaning: "“Ya Allah, ampunilah aku, sayangilah aku, cukupkanlah aku, tunjukilah aku, dan berilah aku rezeki.”",
            source: "HR. At-Tirmidzi no. 284",
          ),
          GuideItem(
            title: "Rakaat berikutnya",
            text: "Sesudah sujud kedua, berdiri sambil bertakbir dan ulangi dari Al-Fatihah (tanpa doa iftitah). Pada rakaat kedua duduk tasyahud; jika salat tiga atau empat rakaat, berdiri lagi sampai rakaat terakhir, lalu tasyahud akhir dan salam.",
          ),
          GuideItem(
            title: "11. Tasyahud",
            text: "Tasyahud awal (rakaat kedua salat tiga atau empat rakaat): duduk iftirasy. Tasyahud akhir sebelum salam, termasuk pada salat dua rakaat: duduk tawarruk. Salawat dibaca pada kedua tasyahud.",
            arabic: "التَّحِيَّاتُ لِلَّهِ، وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلاَمُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلاَمُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ. أَشْهَدُ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ",
            latin: "At-tahiyyātu lillāhi wash-shalawātu wath-thayyibāt. As-salāmu ‘alaika ayyuhan-nabiyyu wa rahmatullāhi wa barakātuh. As-salāmu ‘alainā wa ‘alā ‘ibādillāhish-shālihīn. Asyhadu allā ilāha illallāh, wa asyhadu anna Muhammadan ‘abduhū wa rasūluh.",
            meaning: "“Segala penghormatan, salawat, dan kebaikan milik Allah. Semoga keselamatan, rahmat, dan berkah Allah tercurah kepadamu wahai Nabi. Semoga keselamatan tercurah kepada kami dan hamba-hamba Allah yang saleh. Aku bersaksi tidak ada tuhan selain Allah dan aku bersaksi Muhammad hamba dan utusan-Nya.”",
            source: "HR. Al-Bukhari no. 831",
          ),
          GuideItem(
            title: "12. Salawat",
            text: "Sesudah tasyahud awal maupun akhir.",
            arabic: "اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ، وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ، وَعَلَى آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ، وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ",
            latin: "Allāhumma shalli ‘alā Muhammad wa ‘alā āli Muhammad, kamā shallaita ‘alā Ibrāhīma wa ‘alā āli Ibrāhīm, innaka hamīdum majīd. Allāhumma bārik ‘alā Muhammad wa ‘alā āli Muhammad, kamā bārakta ‘alā Ibrāhīma wa ‘alā āli Ibrāhīm, innaka hamīdum majīd.",
            meaning: "“Ya Allah, limpahkanlah rahmat kepada Muhammad dan keluarganya sebagaimana kepada Ibrahim dan keluarganya, sungguh Engkau Maha Terpuji lagi Mahamulia. Ya Allah, berkahilah Muhammad dan keluarganya sebagaimana Engkau memberkahi Ibrahim dan keluarganya, sungguh Engkau Maha Terpuji lagi Mahamulia.”",
            source: "HR. Al-Bukhari no. 3370",
          ),
          GuideItem(
            title: "Doa pada tasyahud awal",
            text: "Menurut Tarjih dibaca setelah salawat pada tasyahud awal.",
            arabic: "اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي ظُلْمًا كَثِيرًا، وَلاَ يَغْفِرُ الذُّنُوبَ إِلاَّ أَنْتَ، فَاغْفِرْ لِي مَغْفِرَةً مِنْ عِنْدِكَ، وَارْحَمْنِي، إِنَّكَ أَنْتَ الْغَفُورُ الرَّحِيمُ",
            latin: "Allāhumma innī zhalamtu nafsī zhulman katsīran, wa lā yaghfirudz-dzunūba illā anta, faghfir lī maghfiratan min ‘indika warhamnī, innaka antal-ghafūrur-rahīm",
            meaning: "“Ya Allah, aku banyak menzalimi diriku, dan tidak ada yang mengampuni dosa selain Engkau. Ampunilah aku dengan ampunan dari sisi-Mu dan rahmatilah aku. Sungguh Engkau Maha Pengampun, Maha Penyayang.”",
            source: "HR. Al-Bukhari no. 6326",
          ),
          GuideItem(
            title: "Doa pada tasyahud akhir",
            arabic: "اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ جَهَنَّمَ وَمِنْ عَذَابِ الْقَبْرِ وَمِنْ فِتْنَةِ الْمَحْيَا وَالْمَمَاتِ وَمِنْ شَرِّ فِتْنَةِ الْمَسِيحِ الدَّجَّالِ",
            latin: "Allāhumma innī a‘ūdzu bika min ‘adzābi jahannam, wa min ‘adzābil-qabr, wa min fitnatil-mahyā wal-mamāt, wa min syarri fitnatil-masīhid-dajjāl",
            meaning: "“Ya Allah, aku berlindung kepada-Mu dari azab Jahanam, azab kubur, fitnah hidup dan mati, serta keburukan fitnah Dajjal.”",
            source: "HR. Muslim no. 588",
          ),
          GuideItem(
            title: "13. Salam",
            text: "Hanya sesudah tasyahud akhir: menoleh ke kanan lalu ke kiri. Menurut HPT boleh dengan atau tanpa “wa barakātuh”. Dalam riwayat Abu Dawud di bawah, “wa barakātuh” hanya pada salam ke kanan.",
            arabic: "السَّلاَمُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ",
            latin: "As-salāmu ‘alaikum wa rahmatullāhi wa barakātuh",
            meaning:
                "“Semoga keselamatan, rahmat, dan berkah Allah atas kalian.”",
            source: "HR. Abu Dawud no. 997",
          ),
        ],
      ),
      GuideSection(
        title: "Sesudah salat",
        items: [
          GuideItem(
            title: "Istigfar tiga kali, lalu",
            text: "Kemudian berzikir, misalnya tasbih, tahmid, dan takbir masing-masing 33 kali.",
            arabic: "اللَّهُمَّ أَنْتَ السَّلاَمُ وَمِنْكَ السَّلاَمُ تَبَارَكْتَ ذَا الْجَلاَلِ وَالإِكْرَامِ",
            latin: "Allāhumma antas-salām wa minkas-salām, tabārakta dzal-jalāli wal-ikrām",
            meaning: "“Ya Allah, Engkaulah Maha Sejahtera, dari-Mu kesejahteraan. Mahaberkah Engkau, Pemilik keagungan dan kemuliaan.”",
            source: "HR. Muslim no. 591",
          ),
        ],
      ),
      GuideSection(
        title: "Kesalahan yang sering terjadi",
        items: [
          GuideItem(
            title: "Hindari",
            text: "• Terburu-buru tanpa tuma’ninah (HR. Al-Bukhari, hadis orang yang salatnya keliru).\n• Melafalkan niat dengan suara.\n• Sujud tanpa menempelkan hidung atau mengangkat kaki dari lantai.\n• Memandang ke atas.\n• Mendahului imam.\n• Membaca Al-Qur’an tanpa memperhatikan tajwid dan makna.",
          ),
        ],
      ),
      GuideSection(
        title: "Jenis-jenis salat",
        items: [
          GuideItem(
            title: "Salat wajib",
            text: "Subuh 2 rakaat, Zuhur 4, Asar 4, Magrib 3, Isya 4. Laki-laki wajib salat Jumat sebagai pengganti Zuhur.",
          ),
          GuideItem(
            title: "Keringanan",
            text: "Musafir boleh mengqasar (4 menjadi 2) dan menjamak (Zuhur dengan Asar, Magrib dengan Isya). Orang sakit salat sesuai kemampuan: duduk atau berbaring.",
          ),
          GuideItem(
            title: "Salat sunah",
            text: "Rawatib, duha, tahajud dan witir, tahiyatul masjid, dan lainnya. Lihat Panduan Salat Sunah.",
          ),
        ],
      ),
    ],
    sources: [
      "Suara Muhammadiyah, \"Bacaan Sholat Muhammadiyah\" (merujuk Himpunan Putusan Tarjih)",
      "Himpunan Putusan Tarjih (HPT), Kitab Salat",
      "Ensiklopedia Tarjih (tarjih.muhammadiyah.or.id)",
    ],
  ),
  Guide(
    id: "mandi",
    title: "Panduan Mandi Wajib",
    subtitle: "Sebab dan tata cara mandi janabah",
    sections: [
      GuideSection(
        title: "Kapan wajib",
        items: [
          GuideItem(
            title: "Sebab",
            text: "Sesudah hubungan suami istri, keluar mani (termasuk mimpi basah), dan selesai haid atau nifas.",
          ),
        ],
      ),
      GuideSection(
        title: "Tata cara",
        items: [
          GuideItem(
            title: "1. Niat",
            text: "Ikhlas karena Allah, di dalam hati.",
          ),
          GuideItem(title: "2. Tangan", text: "Basuh kedua tangan."),
          GuideItem(
            title: "3. Kemaluan",
            text: "Bersihkan dengan tangan kiri, lalu gosokkan tangan ke tanah atau pakai sabun.",
          ),
          GuideItem(
            title: "4. Wudhu",
            text: "Berwudhu seperti wudhu untuk salat.",
          ),
          GuideItem(
            title: "5. Kepala",
            text: "Tuangkan air ke kepala, masukkan jari ke pangkal rambut dan gosok.",
          ),
          GuideItem(
            title: "6. Seluruh badan",
            text: "Ratakan air ke seluruh badan sambil digosok, mulai sisi kanan lalu kiri, tiga kali.",
          ),
          GuideItem(
            title: "7. Rambut",
            text: "Lepaskan ikatan rambut, atau cukup disiram.",
          ),
          GuideItem(
            title: "8. Kaki",
            text: "Basuh kedua kaki tiga kali, dahulukan kanan. Jangan boros air.",
            source: "Majelis Tarjih dan Tajdid PWM DIY, Tuntunan Thaharah (tarjih.or.id)",
          ),
        ],
      ),
    ],
    sources: [
      "Majelis Tarjih dan Tajdid PWM DIY, Tuntunan Thaharah (tarjih.or.id)",
      "QS. Al-Ma’idah: 6 dan An-Nisa’: 43",
    ],
  ),
  Guide(
    id: "wudhu",
    title: "Panduan Wudhu",
    subtitle: "Syarat, tata cara, dan pembatal wudhu",
    sections: [
      GuideSection(
        title: "Syarat dan rukun",
        items: [
          GuideItem(
            title: "Syarat",
            text: "Islam, berakal, memakai air yang suci dan menyucikan, serta tidak ada penghalang air ke kulit (cat, lem, dan sejenisnya).",
          ),
          GuideItem(
            title: "Yang wajib (QS. Al-Ma’idah: 6)",
            text: "Membasuh muka, membasuh tangan sampai siku, mengusap kepala, dan membasuh kaki sampai mata kaki, disertai niat.",
          ),
        ],
      ),
      GuideSection(
        title: "Tata cara",
        items: [
          GuideItem(
            title: "1. Baca basmalah",
            arabic: "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ",
            latin: "Bismillāhir-rahmānir-rahīm",
            meaning: "“Dengan nama Allah Yang Maha Pengasih, Maha Penyayang.”",
            source: "QS. Al-Fatihah: 1",
          ),
          GuideItem(
            title: "2. Niat",
            text: "Ikhlas karena Allah, di dalam hati.",
          ),
          GuideItem(
            title: "3. Telapak tangan",
            text: "Basuh kedua telapak tangan tiga kali.",
          ),
          GuideItem(
            title: "4. Gosok gigi",
            text: "Disunahkan menggosok gigi (siwak).",
          ),
          GuideItem(
            title: "5. Berkumur dan istinsyaq",
            text: "Hirup air dari telapak tangan sebelah, berkumur, lalu keluarkan, tiga kali. Sempurnakan selama tidak berpuasa.",
          ),
          GuideItem(
            title: "6. Muka",
            text: "Basuh tiga kali sambil menggosok, usap kedua sudut mata, dan sela-sela jenggot bila ada.",
          ),
          GuideItem(
            title: "7. Tangan",
            text: "Basuh sampai siku tiga kali, dahulukan kanan, gosok dan sela-sela jari.",
          ),
          GuideItem(
            title: "8. Kepala dan telinga",
            text: "Usap kepala satu kali dari depan ke tengkuk lalu kembali, kemudian usap telinga: bagian dalam dengan telunjuk, bagian luar dengan ibu jari.",
          ),
          GuideItem(
            title: "9. Kaki",
            text: "Basuh sampai mata kaki tiga kali, dahulukan kanan, gosok dan sela-sela jari.",
          ),
          GuideItem(
            title: "10. Doa sesudah wudhu",
            arabic: "أَشْهَدُ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ",
            latin: "Asyhadu allā ilāha illallāhu wahdahū lā syarīka lah, wa asyhadu anna Muhammadan ‘abduhū wa rasūluh",
            meaning: "“Aku bersaksi tidak ada tuhan selain Allah semata, tidak ada sekutu bagi-Nya, dan aku bersaksi Muhammad adalah hamba dan utusan-Nya.”",
            source: "HR. Muslim no. 234",
          ),
        ],
      ),
      GuideSection(
        title: "Yang membatalkan wudhu",
        items: [
          GuideItem(
            title: "Menurut Tarjih",
            text: "1. Keluar sesuatu dari salah satu dua jalan (depan atau belakang), termasuk kentut.\n2. Bersetubuh.\n3. Menyentuh kemaluan tanpa penghalang.\n4. Tidur nyenyak dengan berbaring.",
            source: "Majelis Tarjih dan Tajdid PWM DIY, Tuntunan Thaharah (tarjih.or.id)",
          ),
          GuideItem(
            title: "Hilang kesadaran",
            text: "Pingsan, mabuk, atau hilang akal juga membatalkan wudhu.",
            source: "muhammadiyah.or.id, \"Thaharah\" (2020)",
          ),
          GuideItem(
            title: "Bersentuhan laki-laki dan perempuan",
            text: "Menurut Tarjih, persentuhan kulit tidak membatalkan wudhu karena “lāmastum an-nisā’” dimaknai bersetubuh. Sebagian mazhab, termasuk Syafi‘i, berpendapat batal.",
          ),
        ],
      ),
    ],
    sources: [
      "Majelis Tarjih dan Tajdid PWM DIY, Tuntunan Thaharah (tarjih.or.id)",
      "Himpunan Putusan Tarjih (HPT), Kitab Taharah",
    ],
  ),
  Guide(
    id: "puasa",
    title: "Panduan Puasa",
    subtitle: "Niat, amalan, pembatal, dan qada",
    sections: [
      GuideSection(
        title: "Pengantar",
        items: [
          GuideItem(
            title: "Pengertian",
            text: "Menahan diri dari makan, minum, hubungan suami istri, dan hal yang membatalkan, dari terbit fajar sampai terbenam matahari, dengan niat.",
            arabic: "يَٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوا۟ كُتِبَ عَلَيْكُمُ ٱلصِّيَامُ كَمَا كُتِبَ عَلَى ٱلَّذِينَ مِن قَبْلِكُمْ لَعَلَّكُمْ تَتَّقُونَ",
            latin: "Yā ayyuhal-ladzīna āmanū kutiba ‘alaikumush-shiyāmu kamā kutiba ‘alal-ladzīna min qablikum la‘allakum tattaqūn",
            meaning: "“Wahai orang-orang yang beriman, diwajibkan atas kamu berpuasa sebagaimana diwajibkan atas orang sebelum kamu agar kamu bertakwa.”",
            source: "QS. Al-Baqarah: 183",
          ),
        ],
      ),
      GuideSection(
        title: "Syarat dan niat",
        items: [
          GuideItem(
            title: "Yang wajib berpuasa",
            text: "Muslim dan muslimah yang mukalaf (balig dan berakal). Perempuan yang haid atau nifas tidak berpuasa dan wajib mengqada.",
          ),
          GuideItem(
            title: "Niat",
            text: "Puasa Ramadan diniatkan di dalam hati pada malam hari sebelum fajar. Tidak ada lafal niat khusus yang wajib diucapkan.",
          ),
        ],
      ),
      GuideSection(
        title: "Amalan yang dianjurkan",
        items: [
          GuideItem(
            title: "Sahur dan berbuka",
            text: "Akhirkan sahur dan segerakan berbuka.",
          ),
          GuideItem(
            title: "Doa berbuka",
            text: "Dibaca setelah berbuka.",
            arabic: "ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الأَجْرُ إِنْ شَاءَ اللَّهُ",
            latin: "Dzahabazh-zhama’u wabtallatil-‘urūqu wa tsabatal-ajru in syā’allāh",
            meaning: "“Telah hilang dahaga, urat-urat telah basah, dan pahala telah tetap, insya Allah.”",
            source: "HR. Abu Dawud no. 2357",
          ),
          GuideItem(
            title: "Selama Ramadan",
            text: "Salat lail (tarawih), tadarus Al-Qur’an, memperbanyak sedekah, memberi makan orang berbuka, dan iktikaf pada sepuluh hari terakhir.",
          ),
        ],
      ),
      GuideSection(
        title: "Yang membatalkan puasa",
        items: [
          GuideItem(
            title: "Membatalkan",
            text: "1. Makan dan minum dengan sengaja di siang hari. Jika lupa, puasa tidak batal dan boleh dilanjutkan.\n2. Hubungan suami istri di siang hari (wajib qada dan kafarat: memerdekakan budak, jika tidak mampu puasa dua bulan berturut-turut, jika tidak mampu memberi makan 60 orang miskin).\n3. Muntah dengan sengaja.\n4. Haid atau nifas.\n5. Merokok.\n6. Onani.",
            source: "Majelis Tarjih dan Tajdid PP Muhammadiyah, Tuntunan Ibadah di Bulan Ramadan, 2023 (tarjih.or.id)",
          ),
          GuideItem(
            title: "Yang harus dijauhi",
            text: "Berbohong, memfitnah, berkata kotor, bertengkar, berkumur berlebihan, dan hal yang membangkitkan syahwat.",
          ),
        ],
      ),
      GuideSection(
        title: "Qada dan fidyah",
        items: [
          GuideItem(
            title: "Wajib qada",
            text: "Orang sakit biasa dan musafir boleh tidak berpuasa, lalu menggantinya di luar Ramadan (QS. Al-Baqarah: 184).",
          ),
          GuideItem(
            title: "Fidyah",
            text: "Orang tua yang tidak mampu, sakit menahun, perempuan hamil, dan menyusui mengganti dengan fidyah 1 mud (± 0,6 kg) atau lebih makanan pokok per hari. Sebagian ulama mewajibkan qada bagi ibu hamil dan menyusui.",
            source: "Majelis Tarjih dan Tajdid PP Muhammadiyah, Tuntunan Ibadah di Bulan Ramadan, 2023 (tarjih.or.id)",
          ),
        ],
      ),
      GuideSection(
        title: "Puasa sunah",
        items: [
          GuideItem(
            title: "Contoh",
            text: "Senin dan Kamis, tiga hari setiap pertengahan bulan Hijriah, enam hari di bulan Syawal, Arafah, dan Asyura. Dilarang berpuasa pada Idulfitri, Iduladha, dan hari tasyrik.",
          ),
        ],
      ),
    ],
    sources: [
      "Majelis Tarjih dan Tajdid PP Muhammadiyah, Tuntunan Ibadah di Bulan Ramadan, 2023 (tarjih.or.id)",
      "muhammadiyah.or.id, \"Berdasarkan Hadis Sahih, Berikut Doa Buka Puasa\" (2023)",
    ],
  ),
  Guide(
    id: "tayamum",
    title: "Panduan Tayamum",
    subtitle: "Pengganti wudhu dan mandi wajib",
    sections: [
      GuideSection(
        title: "Kapan boleh",
        items: [
          GuideItem(
            title: "Sebab",
            text: "Sakit atau ada bahaya bila memakai air, atau tidak mendapatkan air, misalnya dalam perjalanan (QS. An-Nisa’: 43).",
          ),
        ],
      ),
      GuideSection(
        title: "Tata cara",
        items: [
          GuideItem(
            title: "1. Niat dan basmalah",
            text: "Niat ikhlas karena Allah.",
            arabic: "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ",
            latin: "Bismillāhir-rahmānir-rahīm",
            meaning: "“Dengan nama Allah Yang Maha Pengasih, Maha Penyayang.”",
            source: "QS. Al-Fatihah: 1",
          ),
          GuideItem(
            title: "2. Tepukkan tangan",
            text: "Letakkan kedua telapak tangan satu kali pada tanah atau debu yang suci.",
          ),
          GuideItem(title: "3. Tiup", text: "Tiup kedua telapak tangan."),
          GuideItem(
            title: "4. Usap",
            text: "Usap muka, lalu punggung tangan kanan dengan telapak kiri dan sebaliknya, satu kali, sampai pergelangan.",
            source: "Majelis Tarjih dan Tajdid PWM DIY, Tuntunan Thaharah (tarjih.or.id)",
          ),
          GuideItem(
            title: "Perbedaan pendapat",
            text: "Sebagian mazhab menepuk dua kali dan mengusap sampai siku. Tarjih memilih satu tepukan sampai pergelangan.",
          ),
        ],
      ),
      GuideSection(
        title: "Yang membatalkan",
        items: [
          GuideItem(
            title: "Batal bila",
            text: "Terjadi hal yang membatalkan wudhu, atau sebab bolehnya tayamum sudah hilang (air tersedia atau sudah sembuh).",
          ),
        ],
      ),
    ],
    sources: [
      "Majelis Tarjih dan Tajdid PWM DIY, Tuntunan Thaharah (tarjih.or.id)",
      "muhammadiyah.or.id, \"Batasan Mengusap Tangan Saat Tayammum\" (2021)",
    ],
  ),
  Guide(
    id: "jumat",
    title: "Panduan Salat Jumat",
    subtitle: "Hukum, adab, khutbah, dan salat",
    sections: [
      GuideSection(
        title: "Hukum",
        items: [
          GuideItem(
            title: "Wajib",
            text: "Wajib bagi laki-laki muslim yang balig. Tidak wajib bagi perempuan, anak-anak, orang sakit, dan musafir; mereka salat Zuhur, dan boleh ikut Jumat.",
            arabic: "يَٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوٓا۟ إِذَا نُودِىَ لِلصَّلَوٰةِ مِن يَوْمِ ٱلْجُمُعَةِ فَٱسْعَوْا۟ إِلَىٰ ذِكْرِ ٱللَّهِ وَذَرُوا۟ ٱلْبَيْعَ ۚ ذَٰلِكُمْ خَيْرٌۭ لَّكُمْ إِن كُنتُمْ تَعْلَمُونَ",
            latin: "Yā ayyuhal-ladzīna āmanū idzā nūdiya lish-shalāti min yaumil-jumu‘ati fas‘au ilā dzikrillāhi wa dzarul-bai‘, dzālikum khairul lakum in kuntum ta‘lamūn",
            meaning: "“Wahai orang-orang yang beriman, apabila diseru untuk salat pada hari Jumat, bersegeralah mengingat Allah dan tinggalkanlah jual beli. Itu lebih baik bagimu jika kamu mengetahui.”",
            source: "QS. Al-Jumu'ah: 9",
          ),
        ],
      ),
      GuideSection(
        title: "Sebelum berangkat",
        items: [
          GuideItem(
            title: "Adab",
            text: "Mandi, memakai pakaian terbaik dan wewangian bila ada, lalu berangkat ke masjid dengan tenang.",
          ),
        ],
      ),
      GuideSection(
        title: "Di masjid",
        items: [
          GuideItem(
            title: "Salat sunah",
            text: "Kerjakan tahiyatul masjid dua rakaat, juga bila khutbah sudah dimulai (dikerjakan ringan). Menurut Tarjih tidak ada salat qabliyah Jumat; boleh salat sunah mutlak sebelum khatib naik mimbar.",
          ),
          GuideItem(
            title: "Azan",
            text: "Azan Jumat satu kali, ketika khatib sudah duduk di mimbar.",
          ),
          GuideItem(
            title: "Saat khutbah",
            text: "Diam dan menyimak. Khutbah dua kali diselingi duduk.",
          ),
        ],
      ),
      GuideSection(
        title: "Salat",
        items: [
          GuideItem(
            title: "Dua rakaat",
            text: "Berjamaah dengan bacaan imam dikeraskan. Sesudahnya salat sunah dua atau empat rakaat.",
          ),
        ],
      ),
    ],
    sources: [
      "Ensiklopedia Tarjih (tarjih.muhammadiyah.or.id): \"Beberapa Persoalan Seputar Shalat Jumat\", \"Adakah Shalat Sunnah Qabliyah Jumat?\"",
      "HPT, Kitab Salat Jumat",
    ],
  ),
  Guide(
    id: "sunah",
    title: "Panduan Salat Sunah",
    subtitle: "Rawatib, duha, lail, dan lainnya",
    sections: [
      GuideSection(
        title: "Rawatib",
        items: [
          GuideItem(
            title: "Pengiring salat wajib",
            text: "• Sebelum Subuh 2 rakaat (sangat dianjurkan).\n• Sebelum dan sesudah Zuhur 2 atau 4 rakaat.\n• Sebelum Asar 2 rakaat.\n• Sebelum Magrib 2 rakaat.\n• Sesudah Magrib 2 rakaat.\n• Sesudah Isya 2 atau 4 rakaat.",
          ),
        ],
      ),
      GuideSection(
        title: "Duha",
        items: [
          GuideItem(
            title: "Waktu dan jumlah",
            text: "Sejak matahari naik sampai menjelang Zuhur: 2, 4, atau 8 rakaat, salam setiap dua rakaat.",
          ),
        ],
      ),
      GuideSection(
        title: "Lail (tahajud, witir, tarawih)",
        items: [
          GuideItem(
            title: "Waktu dan jumlah",
            text: "Sesudah Isya sampai sebelum Subuh, sebelas rakaat, atau tiga belas bila ditambah dua rakaat ringan (iftitah) di awal. Caranya beragam, misalnya 4 + 4 + 3 (tanpa tasyahud awal pada rakaat kedua) atau 2 + 2 + 2 + 2 + 2 + 1.",
            source: "Majelis Tarjih dan Tajdid PP Muhammadiyah, Tuntunan Ibadah di Bulan Ramadan, 2023 (tarjih.or.id)",
          ),
          GuideItem(
            title: "Qunut witir",
            text: "Muhammadiyah tidak mengamalkannya; ulama lain ada yang mengamalkan.",
            source: "Ensiklopedia Tarjih, \"Mengapa Muhammadiyah Tidak Mengamalkan Qunut?\"",
          ),
          GuideItem(
            title: "Sesudah witir",
            text: "Dibaca tiga kali, suara dikeraskan dan dipanjangkan pada yang ketiga.",
            arabic: "سُبْحَانَ الْمَلِكِ الْقُدُّوسِ",
            latin: "Subhānal-malikil-quddūs",
            meaning: "“Mahasuci Raja Yang Mahasuci.”",
            source: "HR. An-Nasa'i no. 1699",
          ),
          GuideItem(
            title: "Lalu dibaca",
            arabic: "رَبُّ الْمَلاَئِكَةِ وَالرُّوحِ",
            latin: "Rabbil-malā’ikati war-rūh",
            meaning: "“Tuhan para malaikat dan Ruh (Jibril).”",
            source: "HR. An-Nasa'i no. 1048",
          ),
        ],
      ),
      GuideSection(
        title: "Lainnya",
        items: [
          GuideItem(
            title: "Tahiyatul masjid",
            text: "Dua rakaat ketika masuk masjid sebelum duduk.",
          ),
          GuideItem(title: "Sesudah wudhu", text: "Dua rakaat."),
          GuideItem(
            title: "Istikharah",
            text: "Dua rakaat lalu berdoa memohon pilihan terbaik.",
          ),
          GuideItem(
            title: "Idulfitri dan Iduladha",
            text: "Dua rakaat tanpa azan dan ikamah. Takbir 7 kali sesudah takbiratul ihram pada rakaat pertama, dan 5 kali sesudah takbir berdiri pada rakaat kedua. Sesudahnya satu khutbah, tanpa duduk di tengahnya.",
          ),
        ],
      ),
    ],
    sources: [
      "Ensiklopedia Tarjih (tarjih.muhammadiyah.or.id): \"Tata Cara Shalat Tahajjud dan Shalat Dhuha\"",
      "HPT, Tuntunan Salat Tathawwu‘",
      "Majelis Tarjih dan Tajdid PP Muhammadiyah, Tuntunan Ibadah di Bulan Ramadan, 2023 (tarjih.or.id)",
    ],
  ),
  Guide(
    id: "zakat",
    title: "Panduan Zakat",
    subtitle: "Zakat fitri dan zakat harta",
    sections: [
      GuideSection(
        title: "Zakat fitri",
        items: [
          GuideItem(
            title: "Kadar",
            text: "Sekitar 2,5 kg beras atau makanan pokok per jiwa; boleh diganti uang senilai.",
          ),
          GuideItem(
            title: "Waktu",
            text: "Boleh sejak awal Ramadan, paling lambat sebelum salat Idulfitri. Sesudah salat Id dihitung sedekah biasa.",
          ),
          GuideItem(
            title: "Penerima",
            text: "Menurut Tarjih, zakat fitri hanya untuk fakir dan miskin; delapan golongan berlaku untuk zakat harta. Mayoritas ulama membolehkan zakat fitri untuk delapan golongan.",
          ),
        ],
      ),
      GuideSection(
        title: "Zakat harta",
        items: [
          GuideItem(
            title: "Syarat",
            text: "Milik penuh, mencapai nisab, dan tersimpan satu tahun Hijriah (haul) untuk emas, uang, dan tabungan.",
          ),
          GuideItem(
            title: "Nisab dan kadar",
            text: "Nisab emas, uang, dan tabungan setara 85 gram emas; kadarnya 2,5%. Hasil pertanian dan ternak punya ketentuan sendiri. Untuk hitungan pribadi, tanyakan kepada Lazismu.",
          ),
        ],
      ),
      GuideSection(
        title: "Delapan golongan penerima",
        items: [
          GuideItem(
            title: "QS. At-Taubah: 60",
            arabic: "۞ إِنَّمَا ٱلصَّدَقَٰتُ لِلْفُقَرَآءِ وَٱلْمَسَٰكِينِ وَٱلْعَٰمِلِينَ عَلَيْهَا وَٱلْمُؤَلَّفَةِ قُلُوبُهُمْ وَفِى ٱلرِّقَابِ وَٱلْغَٰرِمِينَ وَفِى سَبِيلِ ٱللَّهِ وَٱبْنِ ٱلسَّبِيلِ ۖ فَرِيضَةًۭ مِّنَ ٱللَّهِ ۗ وَٱللَّهُ عَلِيمٌ حَكِيمٌۭ",
            latin: "Innamash-shadaqātu lil-fuqarā’i wal-masākīni wal-‘āmilīna ‘alaihā wal-mu’allafati qulūbuhum wa fir-riqābi wal-ghārimīna wa fī sabīlillāhi wabnis-sabīl, farīdhatam minallāh, wallāhu ‘alīmun hakīm",
            meaning: "“Zakat itu hanyalah untuk orang fakir, orang miskin, amil, mualaf, (memerdekakan) hamba sahaya, orang yang berutang, di jalan Allah, dan ibnu sabil, sebagai kewajiban dari Allah. Allah Maha Mengetahui lagi Mahabijaksana.”",
            source: "QS. At-Taubah: 60",
          ),
        ],
      ),
    ],
    sources: [
      "muhammadiyah.or.id, \"Zakat Fitri Boleh Ditunaikan dengan Beras 2,5 Kg\" dan \"Kapan Zakat Fitri Dibayarkan dan Kapan Didistribusikan?\" (2026)",
      "Suara Muhammadiyah, \"Ketentuan Zakat Fitri Menurut Pandangan Muhammadiyah\"",
      "Lazismu (lazismu.org)",
    ],
  ),
  Guide(
    id: "sedekah",
    title: "Panduan Sedekah",
    subtitle: "Makna, keutamaan, dan adab",
    sections: [
      GuideSection(
        title: "Makna",
        items: [
          GuideItem(
            title: "Sedekah luas",
            text: "Sedekah bisa berupa harta, tenaga, ilmu, atau kebaikan lain seperti senyum dan membantu orang. Sedekah sunah, berbeda dengan zakat yang wajib.",
          ),
        ],
      ),
      GuideSection(
        title: "Keutamaan",
        items: [
          GuideItem(
            title: "Dilipatgandakan",
            arabic: "مَّثَلُ ٱلَّذِينَ يُنفِقُونَ أَمْوَٰلَهُمْ فِى سَبِيلِ ٱللَّهِ كَمَثَلِ حَبَّةٍ أَنۢبَتَتْ سَبْعَ سَنَابِلَ فِى كُلِّ سُنۢبُلَةٍۢ مِّا۟ئَةُ حَبَّةٍۢ ۗ وَٱللَّهُ يُضَٰعِفُ لِمَن يَشَآءُ ۗ وَٱللَّهُ وَٰسِعٌ عَلِيمٌ",
            latin: "Matsalul-ladzīna yunfiqūna amwālahum fī sabīlillāhi kamatsali habbatin ambatat sab‘a sanābila fī kulli sumbulatim mi’atu habbah, wallāhu yudhā‘ifu limay yasyā’, wallāhu wāsi‘un ‘alīm",
            meaning: "“Perumpamaan orang yang menginfakkan hartanya di jalan Allah seperti sebutir biji yang menumbuhkan tujuh tangkai, pada setiap tangkai ada seratus biji. Allah melipatgandakan bagi siapa yang Dia kehendaki. Allah Mahaluas, Maha Mengetahui.”",
            source: "QS. Al-Baqarah: 261",
          ),
        ],
      ),
      GuideSection(
        title: "Adab",
        items: [
          GuideItem(
            title: "Jaga pahalanya",
            text: "• Ikhlas karena Allah.\n• Dari harta yang halal dan baik.\n• Tidak diungkit dan tidak menyakiti penerima (QS. Al-Baqarah: 264).\n• Boleh terang-terangan, tetapi sembunyi-sembunyi lebih baik (QS. Al-Baqarah: 271).",
          ),
        ],
      ),
    ],
    sources: [
      "Majelis Tarjih dan Tajdid PP Muhammadiyah, Tuntunan Ibadah di Bulan Ramadan, 2023 (tarjih.or.id)",
      "Al-Qur’an: Al-Baqarah 261–271",
    ],
  ),
];
