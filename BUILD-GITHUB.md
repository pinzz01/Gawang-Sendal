# Build APK lewat GitHub (Termux)

Repo: `pinzz01/Gawang-Sendal`. APK dibuat otomatis oleh GitHub Actions setiap push.

## Persiapan (sekali saja)

```bash
pkg update && pkg install git gh unzip
termux-setup-storage
gh auth login -h github.com -p https -w -s workflow
gh auth setup-git
git config --global user.name "pinzz01"
git config --global user.email "pinzz01@users.noreply.github.com"
```

## Push pertama

Simpan `gawang-sendal.zip` di folder Download, lalu:

```bash
unzip ~/storage/downloads/gawang-sendal.zip -d ~/Gawang-Sendal
cd ~/Gawang-Sendal
git init -b main
git add .
git commit -m "Rilis awal Gawang Sendal"
git remote add origin https://github.com/pinzz01/Gawang-Sendal.git
git push -u origin main
```

Jika push ditolak karena repo sudah berisi file, jalankan `git pull --rebase origin main`, lalu push lagi.

## Update berikutnya

```bash
cd ~/Gawang-Sendal
git add .
git commit -m "Perbaiki kontrol operan"
git push
```

## Ambil APK

```bash
gh run watch
gh run download -n gawang-sendal-apk -D ~/storage/downloads
```

Jika build gagal: `gh run view --log-failed`.

## Aturan commit dan catatan rilis

1. Jika `CHANGELOG.md` ada, isi commit dan catatan rilis mengikuti entri versi terbaru di dalamnya.
2. Bahasa Indonesia baku, profesional, dan singkat.
3. Judul commit maksimal 60 karakter, diawali kata kerja (Tambah, Perbaiki, Ubah, Hapus), tanpa titik.
4. Satu commit untuk satu perubahan.
5. Tulis hanya perubahan yang benar-benar ada di build.
6. Tanpa emoji, kalimat promosi, atau gaya tulisan hasil AI.
7. Jangan memakai pesan kosong makna seperti "update", "fix", atau "coba".

Contoh:

```
Perbaiki arah tendangan saat pemain diam
```

## Rilis versi

Setelah build berhasil dan APK sudah diunduh:

```bash
gh release create v1.0.0 ~/storage/downloads/gawang-sendal.apk \
  --title "Gawang Sendal v1.0.0" \
  --notes "- Pertandingan 3 lawan 3
- Kontrol sentuh"
```

Ganti nomor versi dan catatan sesuai `CHANGELOG.md`.
