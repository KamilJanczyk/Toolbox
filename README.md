# Toolbox IT - Zestaw Automatyzacji Stacji Roboczych

Zestaw narzędzi administracyjnych i skryptów automatyzacji dla systemów Windows, łączący funkcje wiersza poleceń (CLI) z interaktywnym panelem graficznym (WPF/XAML).

## Składniki projektu

1. **Toolbox.ps1** - Główny panel graficzny WPF/XAML integrujący moduły systemowe:
   - Zarządzanie aplikacjami WinGet (profile instalacji, audyt stanu, masowa aktualizacja).
   - Pobieranie multimediów z YouTube (yt-dlp, formaty wideo, MP3 128-320 kbps, napisy i ścieżki językowe).
   - Konwerter wideo do MKV (akceleracja GPU: NVENC, QuickSync, AMF, programowy fallback CPU, zachowanie napisów).
   - Generator animacji GIF (przycinanie czasowe, paleta 256 kolorów bez bandingu, rejestracja pełnego pulpitu lub wybranego obszaru, obsługa sesji RDP i konsoli fizycznej).
   - Interaktywny selektor wycinka ekranu (półprzezroczysty celownik z podglądem wymiarów w czasie rzeczywistym).
   - Pływający pasek zatrzymywania z licznikiem czasu nagrywania oraz globalne skróty klawiszowe F9 i Ctrl+Shift+S.
   - Sanityzacja i Diagnostyka Dysków (blokada dysku C:, diagnostyka SMART, obsługa dysków RAW i bez liter, usuwanie wszystkich partycji, inicjalizacja GPT, pełne szyfrowanie BitLocker i Crypto-Shredding).
   - Zintegrowany dziennik zdarzeń i postępu w czasie rzeczywistym.

2. **ToolboxEngine.psm1 / ToolboxEngine.psd1** - Moduł silnika logiki biznesowej:
   - Klasa C# ToolboxEngine.ScreenRecorder umożliwiająca bezpośredni zrzut klatek pulpitu lub wybranego wycinka do silnika FFmpeg z poprawną obsługą sesji RDP (brak błędu gdigrab error 5) i kursora myszy.
   - Centralne funkcje weryfikacji i instalacji zależności (Ensure-FFmpeg, Ensure-YtDlp).
   - Bezpieczne transkodowanie MKV i generowanie GIF z walidacją integralności plików wyjściowych przed usunięciem pliku źródłowego.
   - Weryfikacja kontekstu uprawnień administracyjnych (Test-IsAdmin).
   - Funkcje inwentaryzacji dysków (Get-StorageDriveInventory), diagnostyki SMART (Get-DiskHealthReport), usuwania partycji (Clear-StorageDisk), montowania/inicjalizacji (Mount-OrInitializeDisk) oraz niszczenia kryptograficznego (Start-BitLockerCryptoShred).

3. **Convert-ToMKV.ps1** - Konsolowy konwerter multimediów do formatu MKV z obsługą akceleracji GPU i zachowaniem wszystkich strumieni (wideo, audio, napisy).

4. **Convert-ToGIF.ps1** - Konsolowy generator animacji GIF z plików wideo oraz bezpośredniej rejestracji ekranu (pełny pulpit lub wycinek o zadanych współrzędnych).

5. **Download-YouTube.ps1** - Konsolowy skrypt pobierania wideo i audio przy użyciu yt-dlp z zabezpieczeniem przed wstrzykiwaniem flag CLI.

6. **InstalacjaApek.ps1** - Skrypt cichej instalacji podstawowych pakietów oprogramowania za pośrednictwem menedżera WinGet z prawidłową weryfikacją kodów wyjścia procesów.

7. **Sanitize-Disk.ps1** - Konsolowy skrypt bezpiecznej sanityzacji i audytu nośników danych (SMART, BitLocker Full Disk Encryption, NIST SP 800-88 Crypto-Shredding).

8. **Create-Shortcut.ps1** - Generator skrótu na Pulpicie z przypisaną wielorozdzielczą ikoną `toolbox.ico`.

## Wymagania systemowe

- System operacyjny: Windows 10 / Windows 11 / Windows Server 2019+
- Środowisko: Windows PowerShell 5.1 lub PowerShell 7+
- Zależności zewnętrzne (instalowane automatycznie w razie braku):
  - FFmpeg (pakiet Gyan.FFmpeg instalowany przez WinGet)
  - yt-dlp (pakiet WinGet lub oficjalne wydanie GitHub Releases)

## Przykłady użycia CLI

Konwersja pojedynczego pliku wideo do formatu MKV z automatycznym wykrywaniem GPU:
```powershell
.\Convert-ToMKV.ps1 -Path "C:\Wideo\film.mp4" -Encoder Auto -Codec H.264
```

Wsadowa rekursywna konwersja folderu z usunięciem plików źródłowych po sukcesie:
```powershell
.\Convert-ToMKV.ps1 -Path "C:\Wideo\" -Recurse -DeleteOriginal
```

Generowanie animacji GIF z wycinka czasowego pliku wideo:
```powershell
.\Convert-ToGIF.ps1 -Path "C:\Wideo\klip.mp4" -StartTime "00:00:10" -Duration 4 -Fps 15 -Width 640
```

Rejestracja pełnego pulpitu do formatu GIF:
```powershell
.\Convert-ToGIF.ps1 -RecordScreen -Duration 5 -Delay 3 -Width 640
```

Rejestracja wybranego wycinka ekranu przy użyciu geometrii X11 (szerokość x wysokość + X + Y):
```powershell
.\Convert-ToGIF.ps1 -RecordScreen -Region "800x600+100+100" -Duration 5 -Delay 2
```

Rejestracja wycinka ekranu z parametrami szczegółowymi:
```powershell
.\Convert-ToGIF.ps1 -RecordScreen -CropX 100 -CropY 100 -CropWidth 800 -CropHeight 600 -Duration 5
```

Pobieranie materiału wideo w rozdzielczości 1080p:
```powershell
.\Download-YouTube.ps1 -Url "https://www.youtube.com/watch?v=XXXXXXXX" -Format 1080p
```

Ekstrakcja ścieżki dźwiękowej do formatu MP3:
```powershell
.\Download-YouTube.ps1 -Url "https://www.youtube.com/watch?v=XXXXXXXX" -AudioOnly
```

Cicha instalacja zestawu aplikacji administratorskich WinGet:
```powershell
.\InstalacjaApek.ps1
```

Wyświetlenie listy dostępnych dysków niesystemowych (w tym RAW i bez liter):
```powershell
.\Sanitize-Disk.ps1 -List
```

Diagnostyka i odczyt parametrów SMART wybranego dysku lub woluminu:
```powershell
.\Sanitize-Disk.ps1 -DriveLetter E -CheckOnly
.\Sanitize-Disk.ps1 -DiskNumber 1 -CheckOnly
```

Usunięcie wszystkich partycji z dysku fizycznego (stan czysty/RAW):
```powershell
.\Sanitize-Disk.ps1 -DiskNumber 1 -ClearPartitionsOnly
```

Przygotowanie dysku surowego/RAW (inicjalizacja GPT, partycja i litera):
```powershell
.\Sanitize-Disk.ps1 -DiskNumber 1 -InitAndMount -FileSystem NTFS -Label "DyskDane"
```

Pełna procedura Crypto-Shredding (BitLocker Full Disk + formatowanie):
```powershell
.\Sanitize-Disk.ps1 -DriveLetter E
```

Usunięcie partycji przed Crypto-Shreddingiem z formatowaniem exFAT i flagą Force:
```powershell
.\Sanitize-Disk.ps1 -DiskNumber 1 -ClearPartitionsFirst -FileSystem exFAT -Label "DyskUSB" -Force
```

Utworzenie skrótu do panelu Toolbox IT na Pulpicie z dedykowaną ikoną:
```powershell
.\Create-Shortcut.ps1
```
