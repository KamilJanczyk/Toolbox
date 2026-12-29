# Toolbox IT

Modułowy zestaw narzędzi administracyjnych i automatyzacji dla systemu Windows z panelem graficznym WPF/XAML.

## Szybkie uruchomienie zdalne (Standalone)

Uruchomienie bezpośrednio z GitHub w PowerShell bez pobierania repozytorium:

```powershell
irm "https://raw.githubusercontent.com/KamilJanczyk/Toolbox/main/Toolbox-Standalone.ps1" | iex
```

## Architektura projektu

1. **Toolbox.ps1** — lekka powłoka główna okna WPF/XAML (nagłówek z wersją, wspólny dziennik zdarzeń `Write-Log`, obsługa uprawnień Administratora, ładowanie modułu silnika oraz izolowane ładowanie zakładek z katalogu `Tabs\`).
2. **Tabs\** — niezależne moduły poszczególnych zakładek GUI (każdy zawiera własny XAML oraz logikę zdarzeń):
   - `Tabs\Tab-WinGet.ps1` — instalacja aplikacji przez WinGet, profile, audyt stanu i masowa aktualizacja.
   - `Tabs\Tab-YouTube.ps1` — pobieranie wideo/MP3 (`yt-dlp`), biblioteka i synchronizacja playlist, zapamiętywanie ścieżki i ustawień (`%USERPROFILE%\.toolbox\yt_settings.json`), uwierzytelnianie cookies (przeglądarka lub wklejanie JSON/Netscape do `%USERPROFILE%\.ytdlp\cookies.txt`), obsługa Deno/Node JS runtime.
   - `Tabs\Tab-MKV.ps1` — konwerter wideo do MKV (akceleracja GPU NVENC/QSV/AMF oraz CPU, obsługa Drag & Drop).
   - `Tabs\Tab-GIF.ps1` — generator animacji GIF z plików wideo oraz nagrywanie ekranu/wycinka z pływającym paskiem i skrótami `F9` / `Ctrl+Shift+S`.
   - `Tabs\Tab-Sanitize.ps1` — diagnostyka SMART, zarządzanie partycjami, inicjalizacja GPT, formatowanie oraz Crypto-Shredding BitLocker (z ochroną dysku systemowego).
   - `Tabs\Tab-Nmap.ps1` — skanowanie sieci i portów (tryb PowerShell Native oraz integracja z Nmap).
3. **ToolboxEngine.psm1 / ToolboxEngine.psd1** — wspólny silnik logiki (m.in. `Ensure-FFmpeg`, `Ensure-YtDlp`, `ToolboxEngine.ScreenRecorder`, funkcje dyskowe i konwersji).
4. **Create-Shortcut.ps1** — skrypt pomocniczy tworzący skrót do `Toolbox.ps1` na Pulpicie z ikoną `toolbox.ico` (z flagą uruchamiania jako Administrator).
5. **Build-Standalone.ps1** i **Toolbox-Standalone.ps1** — skrypt kompilujący `ToolboxEngine.psm1`, wszystkie pliki z `Tabs\`, `Toolbox.ps1` oraz ikony w jeden plik uruchomieniowy (automatyzowany również przez `.github\workflows\build-standalone.yml`).

## Wymagania

- Windows 10 / Windows 11 / Windows Server 2019+
- Windows PowerShell 5.1 lub PowerShell 7+
- Zależności instalowane automatycznie przy pierwszym użyciu: `FFmpeg`, `yt-dlp` (oraz opcjonalnie `deno`/`node` dla pełnej ekstrakcji YouTube).

## Uruchomienie lokalne

Uruchomienie panelu graficznego z lokalnego repozytorium:

```powershell
.\Toolbox.ps1
```

Utworzenie skrótu na Pulpicie z ikoną `toolbox.ico`:

```powershell
.\Create-Shortcut.ps1
```

Przebudowanie wersji jednopikowej po edycji modułów w `Tabs\`:

```powershell
.\Build-Standalone.ps1
```
