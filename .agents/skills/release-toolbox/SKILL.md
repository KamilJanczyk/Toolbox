---
name: release-toolbox
description: >-
  Procedura wydawania nowej wersji Toolbox IT: konserwatywne podbicie wersji
  w ToolboxEngine.psd1, synchronizacja fallbackow, przebudowa Toolbox-Standalone.ps1,
  walidacja skladni PowerShell i XML/XAML oraz sprawdzenie stanu Git.
---

# Release Toolbox IT

Wykonaj poniższe kroki w podanej kolejności podczas przygotowywania każdej zmiany do publikacji pod linkiem `irm ... | iex`.

## 1. Podbicie wersji (małe kroki)
- Odczytaj bieżący `ModuleVersion` z `ToolboxEngine.psd1`.
- Podbij wyłącznie ostatni człon (**patch**), np. `0.2.12` -> `0.2.13` (chyba że użytkownik wskaże konkretną wersję).
- Zaktualizuj `ModuleVersion` w `ToolboxEngine.psd1` oraz wartości fallback w `Toolbox.ps1` (`txtAppVersion` i `$appVersion`) i `Build-Standalone.ps1` (`$script:ToolboxVersion`).

## 2. Przebudowa pliku standalone
Uruchom kompilator z pominięciem ExecutionPolicy:

```powershell
powershell.exe -ExecutionPolicy Bypass -File "Z:\GIT\Projekty\Toolbox\Build-Standalone.ps1"
```

## 3. Walidacja składni i XAML
Sprawdź składnię wszystkich plików źródłowych oraz `Toolbox-Standalone.ps1` przy użyciu `[System.Management.Automation.Language.Parser]::ParseFile`. Dla każdej zmodyfikowanej zakładki sprawdź poprawność XML zwracanego przez funkcję `Get-Tab*Xaml`.

## 4. Publikacja Git (wyłącznie na polecenie użytkownika)
- Sprawdź `git status` i upewnij się, że w repozytorium nie ma zbędnych pojedynczych skryptów poza aplikacją.
- Utwórz czytelny commit zawierający numer nowej wersji oraz wypchnij zmiany na `origin/main`.
- Pamiętaj, że `raw.githubusercontent.com` może buforować plik do kilku minut po `git push`.
