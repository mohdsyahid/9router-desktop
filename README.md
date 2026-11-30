# 9Router Desktop

Klik icon desktop → 9Router jalan dalam system tray (background). Tak perlu buka terminal dan taip `9router` tiap hari.

## Apa dia buat

1. Semak update dari npm registry.
2. Kalau ada versi baru → tutup 9Router yang jalan, `npm install -g 9router`, lepas tu start semula.
3. Kalau belum jalan → start `9router --tray`.
4. Kalau dah jalan → buka dashboard `http://localhost:20128/dashboard`.

Update disemak paling banyak setiap 6 jam (cache), supaya klik tak rasa lambat.

## Install (Windows)

1. Pastikan dah pasang: `npm install -g 9router`
2. Bina shortcut desktop:

```powershell
powershell -ExecutionPolicy Bypass -File install-shortcut.ps1
```

3. Double-click **9Router** kat desktop. Siap.

## Fail

| Fail | Peranan |
|---|---|
| `launcher.ps1` | Logik utama: update check + launch tray |
| `9router-desktop.vbs` | Entry double-click tanpa tetingkap terminal |
| `install-shortcut.ps1` | Cipta shortcut desktop `9Router.lnk` |
| `generate-icon.ps1` | Jana `9router.ico` |
| `9router.ico` | Ikon shortcut |

## Nak stop 9Router

Klik kanan ikon tray 9Router (kalau ada menu quit), atau:

```powershell
Get-NetTCPConnection -LocalPort 20128 -State Listen |
  Select-Object -Unique OwningProcess |
  ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }
```

## macOS / Linux

9Router sendiri ada `--tray`. Untuk launch cepat:

```bash
9router --tray --skip-update
```

Port default `20128`.