# Toolbox IT

Modułowy zestaw narzędzi administracyjnych i automatyzacji dla systemu Windows, łączący panel graficzny WPF/XAML z niezależnymi skryptami wiersza poleceń (CLI).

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
3. **Build-Standalone.ps1** i **Toolbox-Standalone.ps1** — skrypt kompilujący `ToolboxEngine.psm1`, wszystkie pliki z `Tabs\`, `Toolbox.ps1` oraz ikony w jeden plik uruchomieniowy (automatyzowany również przez `.github\workflows\build-standalone.yml`).
4. **ToolboxEngine.psm1 / ToolboxEngine.psd1** — wspólny silnik logiki (m.in. `Ensure-FFmpeg`, `Ensure-YtDlp`, `ToolboxEngine.ScreenRecorder`, funkcje dyskowe i konwersji).
5. **Skrypty CLI** — samodzielne narzędzia konsolowe: `InstalacjaApek.ps1`, `Download-YouTube.ps1`, `Convert-ToMKV.ps1`, `Convert-ToGIF.ps1`, `Sanitize-Disk.ps1` oraz `Create-Shortcut.ps1` (tworzy skrót na Pulpicie z ikoną `toolbox.ico`).

## Wymagania

- Windows 10 / Windows 11 / Windows Server 2019+
- Windows PowerShell 5.1 lub PowerShell 7+
- Zależności instalowane automatycznie przy pierwszym użyciu: `FFmpeg`, `yt-dlp` (oraz opcjonalnie `deno`/`node` dla pełnej ekstrakcji YouTube).

## Przykłady użycia lokalnego i CLI

Uruchomienie panelu graficznego z lokalnego repozytorium:

```powershell
.\Toolbox.ps1
```

Przebudowanie wersji jednopikowej po edycji modułów w `Tabs\`:

```powershell
.\Build-Standalone.ps1
```

Konwersja pojedynczego pliku wideo do MKV z automatycznym wyborem GPU:

```powershell
.\Convert-ToMKV.ps1 -Path "C:\Wideo\film.mp4" -Encoder Auto -Codec H.264
```

Wsadowa konwersja folderu do MKV z usunięciem oryginałów po weryfikacji:

```powershell
.\Convert-ToMKV.ps1 -Path "C:\Wideo\" -Recurse -DeleteOriginal
```

Generowanie GIF z wycinka filmu:

```powershell
.\Convert-ToGIF.ps1 -Path "C:\Wideo\klip.mp4" -StartTime "00:00:10" -Duration 4 -Fps 15 -Width 640
```

Nagranie wybranego wycinka ekranu do GIF:

```powershell
.\Convert-ToGIF.ps1 -RecordScreen -CropX 100 -CropY 100 -CropWidth 800 -CropHeight 600 -Duration 5
```

Pobieranie wideo z YouTube w 1080p (opcjonalnie z cookies z pliku lub przeglądarki):

```powershell
.\Download-YouTube.ps1 -Url "https://www.youtube.com/watch?v=XXXXXXXX" -Format 1080p
```

Ekstrakcja ścieżki audio MP3 z YouTube:

```powershell
.\Download-YouTube.ps1 -Url "https://www.youtube.com/watch?v=XXXXXXXX" -AudioOnly
```

Cicha instalacja pakietów WinGet z listy administratora:

```powershell
.\InstalacjaApek.ps1
```

Lista dysków niesystemowych oraz diagnostyka SMART:

```powershell
.\Sanitize-Disk.ps1 -List
.\Sanitize-Disk.ps1 -DiskNumber 1 -CheckOnly
```

Pełna sanityzacja dysku (BitLocker Crypto-Shredding + formatowanie):

```powershell
.\Sanitize-Disk.ps1 -DiskNumber 1 -ClearPartitionsFirst -FileSystem exFAT -Label "DyskUSB" -Force
```
