<p align="center">
  <img src="docs/brand/mojojo.svg" width="100%" alt="moJoJo — среда разработки на Mojo для Windows x64">
</p>

<p align="center">
  Пишите код, запускайте тесты и отлаживайте программы для Windows в среде на <strong>Mojo</strong>.
</p>

<p align="center">
  <a href="https://github.com/ZHEEZL/moJoJo/releases/latest/download/moJoJoSetup.exe"><img src="docs/brand/download-ru.svg" width="280" alt="Скачать moJoJoSetup.exe для Windows x64"></a>
</p>

<p align="center">
  <a href="#быстрый-старт">Быстрый старт</a> &nbsp;·&nbsp;
  <a href="https://github.com/ZHEEZL/moJoJo/releases/latest">Что нового</a> &nbsp;·&nbsp;
  <a href="docs/guide.md">Руководство (EN)</a> &nbsp;·&nbsp;
  <a href="#сборка-из-исходников">Сборка</a> &nbsp;·&nbsp;
  <a href="README.md"><strong>English</strong></a>
</p>

[![Отладчик moJoJo в теме Midnight. Видны стек вызовов, локальные переменные и значение выражения xx + yy](docs/screenshots/debug-ru.png)](docs/screenshots/debug-ru.png)

## Быстрый старт

1. **Установите IDE.** Запустите [moJoJoSetup.exe](https://github.com/ZHEEZL/moJoJo/releases/latest/download/moJoJoSetup.exe). Внутри уже есть MSI. Перед обновлением закройте moJoJo. Проекты и настройки сохранятся.
2. **Установите компилятор.** Скачайте [MojoSetup.exe со страницы Mojo SDK для Windows](https://github.com/ZHEEZL/mojo/releases/tag/windows-v1.4.10). Если IDE не нашла компилятор, откройте **Настройки → Интерпретатор Mojo** и укажите путь к `mojo.cmd`.
3. **Запустите пример.** Откройте папку проекта, сохраните код ниже в `main.mojo` и нажмите <kbd>F5</kbd>. В панели «Запуск» появится `Squared distance: 25`.

<details>
<summary>Зачем в релизе ещё ZIP, MSI и контрольные суммы?</summary>

Выберите один вариант. Для обычной установки достаточно EXE. ZIP позволяет запускать IDE без установки, а отдельный MSI подходит для автоматического развёртывания. У пакетов нет цифровой подписи. Чтобы проверить загрузку, выполните в PowerShell `Get-FileHash .\moJoJoSetup.exe -Algorithm SHA256` и сравните результат со строкой для EXE в файле `SHA256SUMS.txt` из [релиза](https://github.com/ZHEEZL/moJoJo/releases/latest).

</details>

### Попробуйте отладчик

```mojo
def distance_squared(x: Int, y: Int) -> Int:
    var xx = x * x
    var yy = y * y
    var squared = xx + yy
    return squared

def main():
    var x = 3
    var y = 4
    var result = distance_squared(x, y)
    print("Squared distance:", result)
```

Поставьте курсор на строку `var squared = xx + yy`. Нажмите <kbd>Ctrl</kbd> + <kbd>F8</kbd>, чтобы добавить точку останова, затем <kbd>Shift</kbd> + <kbd>F9</kbd>, чтобы начать отладку. Выделите `xx + yy` и нажмите <kbd>Alt</kbd> + <kbd>F8</kbd>. В наблюдениях появится **25** ещё до присваивания. Нажмите <kbd>F8</kbd>, чтобы выполнить строку, или <kbd>F9</kbd>, чтобы продолжить программу.

## Что умеет moJoJo

| Возможность | Как попробовать |
| :--- | :--- |
| Поиск по проекту | Дважды нажмите **Shift** и введите `main.mojo:4:5`, чтобы перейти к строке и столбцу. Поиск учитывает несохранённые правки. |
| Редактор | Откройте один файл в двух панелях. Добавьте следующее совпадение через **Alt+J** или расширьте выделение через **Ctrl+W**. |
| Работа с кодом | Используйте подсказки при импорте, переходите к объявлению через **Ctrl+B** и переименовывайте локальные переменные через **Shift+F6**. |
| Отладка | Задайте условие для точки останова, выведите значение в журнал или выберите кадр стека, чтобы изучить локальные переменные. |
| Тесты | Запускайте тесты файла, папки или проекта. Переходите к месту ошибки, повторяйте упавшие тесты и сравнивайте отчёты. |
| Git и инструменты | Проверяйте изменения перед коммитом, выбирайте файлы, открывайте PowerShell и смотрите LLVM IR или ассемблерный код. |
| Настройки | Нажмите **Ctrl+Alt+S**, чтобы выбрать язык интерфейса, изменить сочетания клавиш, посмотреть образец шрифта или выбрать одну из девяти тем. |

<details>
<summary><strong>Галерея</strong> · Подсказки, Git, плагины и тема SynthWave ’84</summary>

| Автодополнение и документация | Коммиты и история Git |
| :---: | :---: |
| [![Подсказки для std.os](docs/screenshots/ide-autocomplete.png)](docs/screenshots/ide-autocomplete.png) | [![Выбор файлов и история Git](docs/screenshots/ide-git.png)](docs/screenshots/ide-git.png) |
| **Каталог плагинов** | **SynthWave ’84** |
| [![Настройки плагинов](docs/screenshots/settings-plugins.png)](docs/screenshots/settings-plugins.png) | [![Редактор в теме SynthWave](docs/screenshots/ide-synthwave.png)](docs/screenshots/ide-synthwave.png) |

</details>

## Сборка из исходников

Установите Visual Studio 2022 Build Tools с компонентами для разработки на C++ и нативный Mojo SDK для Windows. Откройте PowerShell в корне репозитория и укажите свой путь к `mojo.cmd`.

```powershell
.\build.ps1 -Release -MojoCmd C:\Mojo\mojo.cmd
.\build\bin\moJoJo.exe
```

Логика редактора, интерфейс и интеграция с компилятором написаны на Mojo. Слой на C++ связывает их с Win32, Direct2D, Scintilla и отладчиком Windows. Для анализа кода IDE использует собственный индекс. [Ограничения анализа и отладки](docs/guide.md#current-limits) описаны в руководстве.

[Горячие клавиши](docs/guide.md#keyboard-shortcuts) · [Создание плагина](docs/guide.md#plugins) · [Планы](ROADMAP.md) · [Сообщить о проблеме](https://github.com/ZHEEZL/moJoJo/issues)

[![Windows CI](https://github.com/ZHEEZL/moJoJo/actions/workflows/ci.yml/badge.svg)](https://github.com/ZHEEZL/moJoJo/actions/workflows/ci.yml)
[![GitHub release](https://img.shields.io/github/v/release/ZHEEZL/moJoJo?color=4379d8&label=release)](https://github.com/ZHEEZL/moJoJo/releases/latest)
[![MIT license](https://img.shields.io/badge/license-MIT-35795c)](LICENSE)

[MIT](LICENSE) · [Scintilla license](third_party/scintilla/License.txt) · [JetBrains Mono license](assets/fonts/OFL.txt)

moJoJo — независимый проект с интерфейсом в стиле PyCharm. Проект не связан с JetBrains и Modular.
