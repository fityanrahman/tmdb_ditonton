# a199-flutter-expert-project

Repository ini merupakan starter project submission kelas Flutter Expert Dicoding Indonesia.

---

## Konfigurasi API TMDB

Aplikasi membutuhkan API key TMDB saat dijalankan. Jangan menuliskan API key langsung di kode atau meng-commit-nya ke repository.

1. Salin `config/tmdb.example.json` menjadi `config/tmdb.json`, lalu isi dengan API key TMDB milikmu:
   ```json
   {
     "TMDB_API_KEY": "your_tmdb_api_key_here"
   }
   ```
   File `config/tmdb.json` sudah masuk `.gitignore`.

2. Jalankan atau build aplikasi dengan `--dart-define-from-file`:
   ```bash
   fvm flutter run --dart-define-from-file=config/tmdb.json
   ```
   atau untuk build APK:
   ```bash
   fvm flutter build apk --dart-define-from-file=config/tmdb.json
   ```
   Alternatif tanpa file: `--dart-define=TMDB_API_KEY=your_key`.

Testing tidak membutuhkan API key karena data source tests menggunakan konfigurasi dummy.

## Tips Submission Awal

Pastikan untuk memeriksa kembali seluruh hasil testing pada submissionmu sebelum dikirimkan. Karena kriteria pada submission ini akan diperiksa setelah seluruh berkas testing berhasil dijalankan.


## Tips Submission Akhir

Jika kamu menerapkan modular pada project, Anda dapat memanfaatkan berkas `test.sh` pada repository ini. Berkas tersebut dapat mempermudah proses testing melalui *terminal* atau *command prompt*. Sebelumnya menjalankan berkas tersebut, ikuti beberapa langkah berikut:
1. Install terlebih dahulu aplikasi sesuai dengan Operating System (OS) yang Anda gunakan.
    - Bagi pengguna **Linux**, jalankan perintah berikut pada terminal.
        ```
        sudo apt-get update -qq -y
        sudo apt-get install lcov -y
        ```
    
    - Bagi pengguna **Mac**, jalankan perintah berikut pada terminal.
        ```
        brew install lcov
        ```
    - Bagi pengguna **Windows**, ikuti langkah berikut.
        - Install [Chocolatey](https://chocolatey.org/install) pada komputermu.
        - Setelah berhasil, install [lcov](https://community.chocolatey.org/packages/lcov) dengan menjalankan perintah berikut.
            ```
            choco install lcov
            ```
        - Kemudian cek **Environtment Variabel** pada kolom **System variabels** terdapat variabel GENTHTML dan LCOV_HOME. Jika tidak tersedia, Anda bisa menambahkan variabel baru dengan nilai seperti berikut.
            | Variable | Value|
            | ----------- | ----------- |
            | GENTHTML | C:\ProgramData\chocolatey\lib\lcov\tools\bin\genhtml |
            | LCOV_HOME | C:\ProgramData\chocolatey\lib\lcov\tools |
        
2. Untuk mempermudah proses verifikasi testing, jalankan perintah berikut.
    ```
    git init
    ```
3. Kemudian jalankan berkas `test.sh` dengan perintah berikut pada *terminal* atau *powershell*.
    ```
    test.sh
    ```
    atau
    ```
    ./test.sh
    ```
    Proses ini akan menjalankan testing untuk semua modul (root app dan `packages/*`) serta men-*generate* laporan coverage di tiap modul.
4. Setelah testing selesai, ringkasan hasil testing akan ditampilkan di terminal dan disimpan di `coverage/summary.txt`. Laporan coverage gabungan tersedia di `coverage/html/index.html`, sedangkan laporan tiap modul tersedia di `packages/<nama_modul>/coverage/html/index.html` dan `coverage/app/html/index.html`.
    - Setiap folder `coverage` modul juga berisi `lcov.info`, `test-results.json`, `test.log`, dan `summary.txt`.
    - Untuk membuka laporan HTML otomatis di browser, jalankan `OPEN_REPORT=1 ./test.sh`.
    - Untuk menjalankan testing hanya pada modul tertentu, contoh: `./test.sh packages/movie`.

