Architecture Decision Records (ADR)

## ADR-1: Pemisahan Kontrak Antar-Modul Menggunakan Abstract Repository, `ActionResult`, dan `Provider`
Author: Steve Alberto
**Context:** Aplikasi PiaraKu dikerjakan paralel oleh tiga anggota di branch berbeda (`modul-a`, `modul-b`, `modul-c`). Padahal fitur di Modul A (`UI-01`, `UI-02`, serta fitur adopsi, perawatan, dan waktu `[isi kode FR]`) butuh membaca saldo koin, stok item tas, dan status ekspedisi dari modul lain, sambil tetap mengikuti arsitektur MVVM murni (`NFR-ARS-02`). Kalau antar-modul langsung saling memanggil class implementasi, pengerjaan bakal saling tunggu dan rawan bentrok saat merge.
**Decision:** Sebelum coding paralel dimulai, seluruh kontrak bersama disepakati di branch `main`. Kontrak ini terdiri dari interface abstract repository berbasis `ChangeNotifier` (`PetRepository`, `GameClockRepository`, `WalletRepository`, `InventoryRepository`, `ExpeditionRepository`, `AchievementRepository`), model domain (`Pet`, `Item`, `InventoryEntry`, `Expedition`, `Achievement`), standar hasil aksi `ActionResult` dan pesan `AppMessages`, serta pemakaian widget bersama (`StatBar`, `AppSnackBar`) dari modul shared. Semua implementasi konkret (`LocalPetRepository`, `LocalGameClockRepository`, `LocalWalletRepository`, `LocalInventoryRepository`, `AppExpeditionRepository`, `LocalAchievementRepository`, `RemoteShopRepository`) dan service (`StorageService`, `ShopService`, `ExpeditionService`) dirakit di satu file `lib/dependencies.dart` memakai `Provider`, sementara `FirstNameScreen` dan `PetScreen` hanya terhubung ke `PetViewModel`.
**Rationale:** Mengacu pada *Flutter Guide to App Architecture* (*Separation of Concerns* dan *Repository Pattern*), lapisan UI dan ViewModel sebaiknya hanya bergantung pada kontrak abstrak repository sebagai *Single Source of Truth* (SSOT), bukan langsung ke detail penyimpanan lokal (`SharedPreferences`) atau implementasi modul lain.
**Rejected alternative:** Mengakses `StorageService` atau `Local*Repository` secara langsung dari ViewModel dan antar-modul, atau memakai state management seperti BLoC. Cara ini ditolak karena bikin kode antar-anggota saling terikat (*tight coupling*), susah dites terpisah, dan tidak sesuai dengan pendekatan MVVM murni berbasis `ChangeNotifier` yang dipakai di kelas.
**Consequences:** Tiap anggota bisa mengerjakan modulnya masing-masing secara paralel dan menggabungkannya di `lib/dependencies.dart` dengan konflik minimal. Kekurangannya, jumlah file interface di awal jadi lebih banyak dan kalau ada perubahan parameter di kontrak tengah jalan harus langsung dikabari ke anggota lain.

---

## ADR-2: Perhitungan Otomatis Status dan Tahap pada Model `Pet` serta Pemusatan Alur Waktu di `AdvanceTimeUseCase`
Author: Steve Alberto
**Context:** Setiap peliharaan punya tahap tumbuh (`PetStage`: Bayi, Remaja, Dewasa) dan kondisi status (`PetStatus`: Sehat, Lapar, Lelah, Sakit) yang nilainya bergantung pada kombinasi `ageHours`, `carePoints`, `hunger`, `happiness`, dan `energy` (`[isi kode FR]`). Selain itu, waktu permainan bisa bertambah dari dua aksi berbeda (*Skip 1 Jam* dan *Tidur +3 Jam*), dan tiap pertambahan jam harus menghitung ulang stat pet di rumah, pet yang sedang ekspedisi, bonus koin harian (*daily allowance*), serta mengecek ekspedisi yang selesai.
**Decision:** Pertama, `stage` dan `status` dibuat sebagai *derived getter* di dalam class `Pet` yang langsung menghitung nilai dari atribut mentah menggunakan batas angka di `GameRules`, sehingga tidak disimpan sebagai field terpisah di `StorageService`. Kedua, seluruh alur pertambahan jam dipusatkan ke satu kelas `AdvanceTimeUseCase` (6 langkah berurutan). Aksi `SleepPetUseCase` tidak mengubah jam atau stat pet lain secara langsung, melainkan memanggil `AdvanceTimeUseCase` untuk maju 3 jam (`GameRules.sleepHours`), sementara aksi lainnya dipecah ke `FeedPetUseCase`, `PlayPetUseCase`, dan `AdoptPetUseCase`.
**Rationale:** Mengacu pada prinsip *Single Source of Truth* dan *Domain Layer (Use Cases)* di *Flutter Guide to App Architecture*, data turunan sebaiknya dihitung dari satu sumber utama agar tidak pernah bentrok, dan logika bisnis yang melibatkan beberapa repository sekaligus perlu dipisahkan ke UseCase agar `PetViewModel` tetap fokus mengatur state tampilan.
**Rejected alternative:** Menyimpan field `stage` dan `status` langsung di penyimpanan lokal serta menulis ulang logika tambah jam di `SleepPetUseCase` maupun `PetViewModel`. Opsi ini ditolak karena rawan data tidak sinkron (misalnya `hunger` sudah 85 tapi `status` lupa diubah jadi `Sakit`) dan membuat kode perhitungan waktu berulang di banyak tempat.
**Consequences:** Status dan tahap pertumbuhan peliharaan selalu akurat mengikuti atribut terbarunya, dan kalau ada bug di perhitungan jam cukup diperbaiki di `AdvanceTimeUseCase`. Konsekuensinya, `AdvanceTimeUseCase` butuh empat repository sekaligus (`PetRepository`, `GameClockRepository`, `WalletRepository`, `ExpeditionRepository`), sehingga di `lib/dependencies.dart` semua repository harus memakai satu instance yang sama.

---

## ADR-3: Pemusatan Konstanta Aturan Permainan di `GameRules` untuk Twist TW-01 (Greedy Cat)
Author: Steve Alberto
**Context:** Pada tahap twist, kelompok mendapatkan **TW-01 (Greedy Cat)** yang menaikkan rasa lapar peliharaan saat di rumah dari `+10` menjadi `+12` per jam (`TW-01`, `[isi kode FR]`), tanpa mengubah laju lapar saat tidur (`+5/jam`) maupun saat ekspedisi (`+5/jam`). Di saat yang sama, file aturan permainan juga dipakai oleh Modul B untuk menerapkan twist **TW-08 (Market Day)**.
**Decision:** Semua angka aturan permainan dikumpulkan sebagai konstanta `static const` di kelas `GameRules` (`lib/domain/rules/game_rules.dart`). Untuk memenuhi TW-01, cukup satu konstanta `GameRules.homeHungerPerHour` yang diubah dari `10` menjadi `12`, lalu dibaca langsung oleh `AdvanceTimeUseCase` tanpa menaruh angka mentah di dalam UseCase maupun `PetViewModel`.
**Rationale:** Mengacu pada prinsip *Separation of Concerns* di *Flutter Guide to App Architecture*, aturan bisnis domain harus dipisahkan dari alur eksekusi dan tampilan UI agar perubahan kebijakan permainan bisa dilakukan di satu tempat yang jelas.
**Rejected alternative:** Menulis angka `12` secara langsung (*hardcode*) di dalam kode perhitungan `AdvanceTimeUseCase`. Cara ini ditolak karena sulit dilacak saat pengecekan twist maupun sidang, dan rawan tidak konsisten jika angka tersebut dipakai di lebih dari satu kelas.
**Consequences:** Perubahan TW-01 sangat rapi karena hanya mengubah satu konstanta tanpa menyentuh alur tidur atau ekspedisi. Kekurangannya, karena `GameRules` dipakai bersama untuk TW-01 dan TW-08, tim harus teliti saat merge jika mengedit baris yang berdekatan di file ini.

---

## ADR-4: Strategi Saldo Koin — Computed vs Stored (FR-TKO-06)
Author: Jonathan Mathew Pidono (2086022510008)

**Context:** Sesuai `FR-TKO-05`, `FR-TKO-06`, `FR-TKO-07`, `NFR-ARS-07`, `NFR-DAT-01`, dan `TC-23`, setiap perubahan koin dari modul mana pun wajib dicatat sebagai `WalletTransaction` (`hour`, `amount`, `description`), saldo koin harus **selalu** sama dengan `100 + jumlah seluruh transaksi`, saldo tidak boleh pernah negatif, dan `WalletScreen` (`UI-04`) menampilkan maksimal 20 transaksi terbaru. Kita harus memutuskan apakah saldo disimpan sebagai field terpisah atau dihitung langsung dari riwayat transaksi.

**Decision:** Kami memilih strategi **computed balance** pada `LocalWalletRepository` (`lib/data/repositories/local_wallet_repository.dart`, implementasi dari kontrak `WalletRepository`). `LocalWalletRepository` hanya menyimpan seluruh daftar `WalletTransaction` ke `StorageService` (`StorageKeys.transactions`). Getter `balance` selalu menghitung `GameRules.initialCoins` (`100`) ditambah total seluruh `_transactions` menggunakan `fold`, getter `recentTransactions` mengembalikan 20 transaksi terbaru (`.reversed.take(GameRules.walletHistoryLimit)`), dan `addTransaction(...)` menolak mutasi (`return false`) jika `balance + amount < 0` (`FR-TKO-07`).

**Rationale:** Mengikuti prinsip *Single Source of Truth (SSOT)* pada *Flutter Guide to App Architecture* serta enkapsulasi state pada *Repository Pattern* di Orlova, Kadah & Blasco (2024, Bab 6). Dengan menurunkan `balance` dari satu sumber data tunggal (`_transactions`), ketidaksinkronan antara angka saldo dan riwayat transaksi secara struktural mustahil terjadi.

**Rejected alternative:** Menyimpan field terpisah `int _balance` di samping `List<WalletTransaction>` di `StorageService` (atau memangkas list tersimpan menjadi hanya 20 transaksi terakhir). Opsi ini ditolak karena menciptakan dua sumber kebenaran yang dapat tidak sinkron jika terjadi bug mutasi atau kegagalan tulis parsial, serta melanggar keterlacakan invarian `FR-TKO-06` (`balance == 100 + sum`).

**Consequences:** Konsistensi saldo pada `TC-23` dan persistensi `NFR-DAT-01` menjadi sangat sederhana (cukup 1 key penyimpanan `StorageKeys.transactions`) dan mudah diuji lewat `FakeWalletRepository` maupun `wallet_repository_test.dart`. Konsekuensinya, perhitungan `balance` berjalan dalam kompleksitas O(n) terhadap total riwayat transaksi dan seluruh riwayat tetap disimpan di `shared_preferences`, namun biayanya sangat kecil untuk skala aplikasi virtual pet lokal.

---

## ADR-5: Error Handling Service, ActionResult & Guard Anti Double-Tap
Author: Jonathan Mathew Pidono (2086022510008)

**Context:** `ShopService` (`SVC-01`) mensimulasikan server lambat (1 detik) dan dapat melempar `Exception('shop_unavailable')` atau `Exception('shop_busy')`. Sementara itu, `FR-TKO-01`, `FR-TKO-03`, `FR-TKO-08`, `NFR-ARS-02`, `NFR-ARS-09`, `NFR-UX-01`, `TC-12`, `TC-13`, dan `TC-26` mewajibkan validasi lokal ditolak tanpa menghubungi server, exception tidak pernah bocor ke View, tombol nonaktif dengan indikator loading selama request, dan ketukan cepat berulang tidak mengirim pembelian ganda.

**Decision:** Kami menerapkan penanganan error terstruktur tanpa `try/catch` di View melalui dua lapisan:
1. `BuyItemUseCase` dan `SellItemUseCase` mengembalikan *sealed class* `ActionResult<T>` (`ActionSuccess` / `ActionRejected(message)`) dengan teks pesan terpusat di `AppMessages`. `BuyItemUseCase` menjalankan urutan validasi lokal `(1) Bola maksimal 1 -> (2) Koin cukup -> (3) Tas penuh` sebelum memanggil `ShopRepository.purchaseItem(...)`, menangkap kegagalan server menjadi `ActionRejected(AppMessages.shopBusy)` tanpa mengubah koin/tas/riwayat, serta menjaga flag `_isPurchasing`.
2. `ShopViewModel` menangkap kegagalan `ShopRepository.fetchCatalog()` ke state `_catalogError` (untuk pesan error + tombol Retry di `ShopScreen`) serta menerapkan guard `_isPurchasing` / `_purchasingItemId` yang men-disable tombol Beli di `CatalogItemTile` dan langsung mengabaikan tap ganda (`if (_isPurchasing) return null`).

**Rationale:** Sesuai pola *MVVM* dan pemisahan tanggung jawab pada *Flutter Guide to App Architecture* serta prinsip *explicit UI state / Result handling* pada Orlova, Kadah & Blasco (2024, Bab 4 & 6). View (`ShopScreen`) tetap murni deklaratif (`NFR-ARS-02`) dan bebas dari exception mentah (`NFR-ARS-09`).

**Rejected alternative:** Menangani `try/catch` langsung di callback `onPressed` pada `ShopScreen`, atau hanya men-disable tombol di UI tanpa guard state di `ShopViewModel` dan `BuyItemUseCase`. Opsi ini ditolak karena melanggar `NFR-ARS-09` (exception sampai ke View), mencampur logika bisnis ke widget, dan masih berisiko mengirim transaksi ganda jika dua tap masuk sebelum UI sempat rebuild (`TC-26`).

**Consequences:** `ShopScreen` dan `CatalogItemTile` tetap bersih, konsisten menampilkan `SnackBar` dari `ActionRejected`, dan seluruh skenario (`TC-12`, `TC-13`, `TC-14`, `TC-26`) dapat diuji deterministik di `test/shop/buy_item_use_case_test.dart` dengan `failureRate: 0` dan `1` (`NFR-TST-02`). Konsekuensinya, dibutuhkan kelas tambahan `ActionResult` dan penjagaan flag loading di ViewModel maupun UseCase.

---

## ADR-6: Desain Implementasi Twist TW-08 (Market Day)
Author: Jonathan Mathew Pidono (2086022510008)

**Context:** Kelompok menerima twist **TW-08 (Market day)** pada Appendix A: *"During Day 3 (Hour 48 to 71), all prices are 20% off, rounded down. The displayed price equals the price paid."* Implementasi harus menjaga `ShopService` tetap *as-is* (Section 2.3), mematuhi `NFR-ARS-05` (repository tidak boleh saling mengenal), `NFR-ARS-06` (antar-modul hanya melalui kontrak abstract), dan `NFR-ARS-10` (angka aturan terpusat di satu tempat).

**Decision:** Seluruh konstanta (`marketDayStartHour = 48`, `marketDayEndHour = 71`, `marketDayDiscountPercent = 20`) dan rumus murni `GameRules.isMarketDay(hour)` serta `GameRules.discountedPrice(basePrice, hour: ...)` memakai aritmetika integer `(basePrice * (100 - 20)) ~/ 100` diletakkan di `lib/domain/rules/game_rules.dart`. `BuyItemUseCase` menerima kontrak `GameClockRepository` lewat constructor dan mengekspos `isMarketDayActive` serta `effectiveUnitPrice(Item)`. `ShopViewModel` mendengarkan `GameClockRepository` (`Listenable`) dan memanggil `displayPriceOf(item) => _buyItemUseCase.effectiveUnitPrice(item)` untuk dirender oleh `ShopScreen` dan `CatalogItemTile` (beserta banner Market Day).

**Rationale:** Mengikuti prinsip *Dependency Inversion* & *Constructor Injection* pada Orlova, Kadah & Blasco (2024, Bab 7) serta aturan *Flutter Guide to App Architecture* bahwa logika lintas-repository (`Shop` + `GameClock`) berada di layer UseCase (`NFR-ARS-05`). Karena harga tampilan (`ShopViewModel.displayPriceOf`) dan harga bayar (`BuyItemUseCase.execute`) memanggil satu fungsi yang sama, syarat *displayed price equals the price paid* terjamin otomatis tanpa mengubah `ShopService`.

**Rejected alternative:** (1) Mengubah `ShopService.fetchCatalog()` agar menerima parameter `hour` dan langsung mengembalikan harga diskon, atau (2) menyuntikkan `GameClockRepository` ke dalam `RemoteShopRepository`. Opsi (1) ditolak karena memodifikasi service *as-is* yang sebenarnya tidak perlu diubah dan membuat harga katalog tidak otomatis berubah ketika jam melewati Jam 48/72 tanpa reload; opsi (2) ditolak karena melanggar `NFR-ARS-05` (repository tidak boleh bergantung pada repository lain).

**Consequences:** `ShopService` dan `RemoteShopRepository` tetap bersih 100%, perubahan harga dan banner Market Day otomatis aktif tepat di Jam 48–71 dan kembali normal di Jam 72 secara *real-time*, serta seluruh batas jam mudah diuji di `test/shop/market_day_twist_test.dart` memakai fake clock. Konsekuensinya, `ShopViewModel` perlu mendaftarkan dan melepas listener ke `GameClockRepository` pada `dispose()`.


---

## ADR-7: Evaluasi Pencapaian Lintas-Modul via `AchievementTracker` dan Banner Global (`UI-07`)
Author: Steven

**Context:** Sesuai `FR-PCP-01`, `FR-PCP-02`, `FR-PCP-03`, `TC-03`, `TC-05`, `TC-09`, `TC-10`, `TC-21`, dan `TC-22`, keenam pencapaian (*Sahabat Pertama*, *Dokter Hewan*, *Penjelajah*, *Keluarga Besar*, *Tumbuh Dewasa*, *Juragan*) harus dievaluasi segera setelah event pemicunya terjadi di Modul A, Modul B, maupun Modul C, tanpa memandang layar mana yang sedang dibuka. Di saat yang sama, `NFR-ARS-05` melarang repository saling mengenal/meng-import dan `NFR-ARS-02` melarang Screen meng-import repository atau use-case lain.

**Decision:** Seluruh logika evaluasi pencapaian dipusatkan di use-case `AchievementTracker` (`lib/domain/usecases/expedition/achievement_tracker.dart`) yang hanya bergantung pada kontrak abstract `AchievementRepository`, `PetRepository`, `ExpeditionRepository`, `WalletRepository`, dan `GameClockRepository` lewat constructor injection. `AchievementTracker` menyediakan method hook untuk Modul A dan C (`onFeedCompleted`, `onPlaySuccess`, `onTimeAdvanced`, `onPetAdopted`, `onExpeditionRewardClaimed`) serta mendengarkan `WalletRepository` (`addListener` dengan guard `_isEvaluatingJuragan`) agar `Juragan` (`balance >= 300`) otomatis terpicu setelah transaksi dari modul mana pun termasuk `SellItemUseCase` di Modul B. Untuk `UI-07`, `LocalAchievementRepository` (`lib/data/repositories/local_achievement_repository.dart`) menyimpan state `latestUnlocked` (yang di-reset `null` saat `load()`), lalu `StatusBarViewModel` (`lib/ui/shared/status_bar_view_model.dart`) mengeksposnya ke `AchievementBanner` (`lib/ui/achievements/widgets/achievement_banner.dart`) di dalam `AppShell` (`lib/app/app_shell.dart`) sehingga muncul di atas layar apa pun yang sedang aktif.

**Rationale:** Mengacu pada *Flutter Guide to App Architecture* (Domain Layer / Use Cases) dan prinsip *Single Source of Truth* (SSOT) pada Orlova, Kadah & Blasco (2024, Bab 6–7), logika bisnis yang menggabungkan beberapa repository wajib berada di layer UseCase agar setiap repository tetap terisolasi (`NFR-ARS-05` & `07`), sementara lapisan presentasi cukup mengamati satu state reaktif via `Listenable`.

**Rejected alternative:** Meletakkan pengecekan pencapaian langsung di dalam masing-masing repository (`LocalPetRepository`, `LocalWalletRepository`, `AppExpeditionRepository`), atau menampilkan banner hanya lewat `SnackBar` lokal di `AchievementScreen`. Opsi pertama ditolak karena membuat antar-repository saling bergantung (melanggar `NFR-ARS-05`), sedangkan opsi kedua ditolak karena tidak memenuhi `FR-PCP-03` yang mewajibkan banner `UI-07` muncul pada layar mana pun saat pencapaian terbuka.

**Consequences:** Penambahan aturan pencapaian baru cukup dilakukan di satu kelas (`AchievementTracker`), mudah diuji dengan fake repository di `test/expedition/`, dan banner global `UI-07` selalu sinkron. Konsekuensinya, Modul A dan Modul C harus memanggil hook `AchievementTracker` (dirakit di `lib/dependencies.dart`), dan di `AppDependencies.build()` `achievementRepository.load()` dimuat lebih dulu sebelum `walletRepository.load()` agar listener `Juragan` tidak terpicu ulang saat startup.

---

## ADR-8: Penanganan Klaim Hadiah Ekspedisi Asinkron (`ClaimRewardUseCase`) dan Konversi Tas Penuh
Author: Steven

**Context:** Fitur klaim hadiah ekspedisi (`FR-EKS-05`, `FR-TKO-02`, `NFR-ARS-09`, `NFR-UX-01`, `TC-19`, `TC-20`) memanggil `ExpeditionService.claimReward` (`SVC-02`) yang mensimulasikan jeda server 1 detik dan dapat melempar `Exception('reward_failed')`. Aplikasi harus menjamin *pending reward* tidak hilang ketika server gagal, mencegah klaim ganda saat tombol ditekan berulang kali (*anti double-tap*), tidak membocorkan exception mentah ke View, serta mengganti hadiah item dengan koin sebesar 50% harga beli (dibulatkan ke bawah) dengan deskripsi `"Hadiah (tas penuh)"` apabila inventori sudah penuh (10 item).

**Decision:** Kami memisahkan tanggung jawab menjadi dua lapisan:
1. Di domain layer, `ClaimRewardUseCase` (`lib/domain/usecases/expedition/claim_reward.dart`) terlebih dahulu memeriksa apakah `pendingReward` masih ada di `ExpeditionRepository.pendingRewards`, lalu memanggil `claimRewardFromServer(...)` di dalam blok `try/catch`. Jika gagal, UseCase langsung mengembalikan `ActionRejected(AppMessages.claimRewardFailed)` tanpa mengubah saldo, inventori, maupun daftar *pending reward*. Jika berhasil, UseCase mencatat koin hadiah (`AppMessages.txExpeditionReward`), mengecek `InventoryRepository.isFull` (menambah item jika muat, atau mencatat transaksi kompensasi `GameRules.sellPriceOf(item.price)` dengan deskripsi `AppMessages.txRewardFullBag` jika penuh), baru menghapus reward lewat `markRewardClaimed(...)` dan memicu `AchievementTracker.onExpeditionRewardClaimed()`.
2. Di presentation layer, `ExpeditionViewModel` (`lib/ui/expeditions/expedition_view_model.dart`) menyimpan state `_claimingRewardId` untuk mengabaikan ketukan ulang selama request berjalan dan menonaktifkan seluruh tombol Klaim pada `PendingRewardTile` (`lib/ui/expeditions/widgets/pending_reward_tile.dart`) disertai `CircularProgressIndicator`.

**Rationale:** Mengacu pada *Flutter Guide to App Architecture* dan Orlova, Kadah & Blasco (2024, Bab 6–7), kesalahan dari data/service layer harus dikonversi menjadi tipe hasil eksplisit (`ActionResult`) sebelum mencapai View agar UI bebas dari penanganan exception mentah (`NFR-ARS-09`), sementara operasi asinkron yang mengubah state penting harus menunggu konfirmasi server terlebih dahulu sebelum menghapus antrean lokal.

**Rejected alternative:** Menghapus *pending reward* sebelum memanggil server (`optimistic delete`), atau menangani `try/catch` serta flag loading langsung di widget `ExpeditionScreen` / `PendingRewardTile`. Opsi pertama ditolak karena jika server gagal hadiah akan hilang permanen (melanggar `TC-19`), sedangkan opsi kedua ditolak karena mencampur logika state/error ke View dan melanggar `NFR-ARS-02` serta `NFR-ARS-09`.

**Consequences:** Saldo dompet, kapasitas tas, dan status *pending reward* tetap konsisten meskipun server gagal atau tombol Klaim ditekan berulang kali, serta seluruh skenario (`TC-19` s.d. `TC-21`) mudah diuji secara deterministik di `test/expedition/claim_reward_use_case_test.dart`. Konsekuensinya, selama satu klaim masih diproses oleh server, tombol Klaim pada item hadiah lain ikut dinonaktifkan sementara untuk menjaga urutan transaksi dan integritas state.
