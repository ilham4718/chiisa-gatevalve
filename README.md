# Chiisa Gate Valve

Generator gate valve rising stem KITZ Fig. FG16F, DN50 sampai DN300, flange PN16.

| Item | Isi |
| --- | --- |
| Versi | 0.1.1 |
| SketchUp | 2020 |
| Paket | `dist/chiisa_gatevalve_v0.1.1.rbz` |

## Fungsi

- Sembilan ukuran DN50-DN300, dimensi dari katalog KITZ.
- Face-to-face EN 558 seri 14, flange EN 1092-1 PN16.
- Handwheel, rising stem, bonnet, dan badan dibentuk per grup - tanpa boolean.
- Ada self-test di dalam SketchUp dan uji headless.

## Cara pakai

1. Extensions > Chiisa Gate Valve > Buat Gate Valve.
2. Pilih ukuran DN.
3. Klik Buat.

## Instalasi

1. Tutup SketchUp.
2. Extension Manager > Install Extension -> pilih `dist/chiisa_gatevalve_v0.1.1.rbz`.
3. Atau salin manual: `chiisa_gatevalve.rb` dan folder `chiisa_gatevalve/` ke `%APPDATA%\SketchUp\SketchUp 20XX\SketchUp\Plugins\`.

## Struktur

```text
chiisa_gatevalve.rb           # loader extension
chiisa_gatevalve/          # modul plugin + ikon
_test/                     # uji headless (tanpa SketchUp)
dist/                      # riwayat rbz
```

## Catatan

- Sumber: katalog KITZ / Kitazawa "PN16 Ductile Iron Rising Stem Gate Valve" Fig. FG16F halaman 4.
- Dimensi katalog, bukan model produksi - verifikasi ulang sebelum dipakai untuk fabrikasi.

## Lisensi

MIT, lihat [LICENSE](LICENSE). Bebas dipakai, diubah, dan dibagikan asal atribusi dipertahankan.

Plugin ini tidak resmi dan tidak berafiliasi dengan Trimble Inc. atau SketchUp. Merek dan data katalog yang disebut adalah milik pemiliknya masing-masing.
