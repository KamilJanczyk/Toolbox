# Zasady projektu Toolbox IT

## Architektura i punkt uruchomieniowy
- Głównym plikiem dystrybucyjnym uruchamianym przez użytkowników jest `Toolbox-Standalone.ps1` (wykonywany zdalnie przez `irm 'https://raw.githubusercontent.com/KamilJanczyk/Toolbox/main/Toolbox-Standalone.ps1' | iex`).
- Kod źródłowy musi pozostać modularny. Każdy moduł/zakładka znajduje się w osobnym, możliwie małym i skupionym pliku:
  - `Toolbox.ps1` — powłoka GUI ładująca silnik i zakładki,
  - `ToolboxEngine.psm1` / `ToolboxEngine.psd1` — wspólne funkcje silnika i manifest wersji,
  - `Tabs\Tab-*.ps1` — niezależne zakładki GUI (`Tab-WinGet.ps1`, `Tab-YouTube.ps1`, `Tab-MKV.ps1`, `Tab-GIF.ps1`, `Tab-Sanitize.ps1`, `Tab-Nmap.ps1`),
  - `Build-Standalone.ps1` — kompilator składający źródła w `Toolbox-Standalone.ps1`.
- W projekcie nie utrzymujemy osobnych, pojedynczych skryptów narzędziowych działających poza aplikacją główną (np. `Convert-ToGIF.ps1`, `Convert-ToMKV.ps1`, `Download-YouTube.ps1`, `Sanitize-Disk.ps1`, `InstalacjaApek.ps1`, `Create-Shortcut.ps1`). Nowa funkcjonalność trafia wyłącznie jako moduł/zakładka aplikacji.

## Wersjonowanie
- Jedynym źródłem prawdy dla numeru wersji jest `ModuleVersion` w `ToolboxEngine.psd1`.
- Wartości zapasowe (`fallback`) w `Toolbox.ps1` i `Build-Standalone.ps1` powinny być utrzymywane w synchronizacji z `ToolboxEngine.psd1`.
- Stosujemy konserwatywne wersjonowanie (małe kroki): każda poprawka lub drobna zmiana podbija wyłącznie ostatni człon **patch** (np. `0.2.12` -> `0.2.13`). Nie podbijamy pochopnie wersji `minor` ani `major`.

## Standardy kodu i UI
- Teksty i komunikaty wewnątrz plików `.ps1` / `.psm1` utrzymujemy w czystym ASCII (bez polskich znaków diakrytycznych), ponieważ `Build-Standalone.ps1` konwertuje znaki na ASCII pod bezpieczne uruchamianie `irm ... | iex` w PowerShell 5.1.
- W XAML zakładek stosujemy ujednoliconą, kompaktową skalę czcionek zdefiniowaną globalnie w `Toolbox.ps1`:
  - standardowe kontrolki i etykiety: `FontSize="11"`,
  - drobne etykiety pomocnicze i badge: `FontSize="10"`,
  - tytuł główny w nagłówku aplikacji: `FontSize="16"`.
- W zakładkach z tabelami/logami wyników przewijana powinna być wyłącznie sekcja wyników (`DataGrid` / `TextBox`), a nie cały formularz w zewnętrznym `ScrollViewer`.
- Wszelkie narzędzia zewnętrzne (np. `nmap.exe`) uruchamiamy bezpośrednio bez pośrednictwa `cmd.exe /c` i bez blokowania wątku UI.

## Wymagania po każdej zmianie
- Zawsze użyć skilla `release-toolbox` (`.agents/skills/release-toolbox/SKILL.md`), gdy przygotowywane jest wydanie zmian: przebudować `Toolbox-Standalone.ps1`, sprawdzić składnię PowerShell i poprawność XAML.
- Przed `git push` zawsze upewnić się, że `Toolbox-Standalone.ps1` został wygenerowany z aktualnych źródeł i ma podbity numer wersji.
