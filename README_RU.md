# Song of Distress · Песнь Бедствия

[English version](README.md)

Культовая кибердека для **Cyberpunk 2077: Phantom Liberty**. `Song of Distress` занимает слот операционной системы, использует ядро **Militech Canto Mk.6** и работает под прошивкой **Nythera**. В игре дека доступна как отдельный предмет.

<img src="icon.png" width="420" alt="Кибердека Nythera в чёрном корпусе с красной подсветкой" />

**Статус:** прототип для Cyberpunk 2077 **2.31 на ПК**. Идёт игровая проверка.

## Что есть в сборке

| Параметр | Значение |
| --- | --- |
| Уровень деки | 5++ |
| Базовая RAM | 16 |
| Слоты скриптов | 10 свободных плюс встроенный `Blackwall Gateway` |
| Разгон (Overclock) | Доступен после открытия штатного перка |
| RAM от имплантов | Удваиваются постоянные положительные прибавки к максимуму RAM |
| Низкий запас RAM | +270% к скорости загрузки скрипта, если в начале загрузки RAM ниже 5 |
| Blackwall Gateway | Смертельное попадание возвращает 90% RAM, потраченной на эту отправку, с округлением вниз |
| Оформление | Своя иконка. Имя в субтитрах — `Nythera «Song of Distress»` |

Удвоение действует, пока дека экипирована. Например, Ex-Disk 5++ даёт **+12 RAM** вместо **+6**. Собственные 16 RAM деки, перки, штрафы и временные эффекты учитываются по обычным правилам.

Возврат за каждый платный перескок Blackwall Gateway рассчитывается по его собственному расходу RAM. Потраченное в Overclock здоровье не возвращается.

## Установка

Нужны **Cyberpunk 2077 2.31**, **Phantom Liberty** и совместимые с 2.31 версии [RED4ext](https://github.com/WopsS/RED4ext/releases), [TweakXL](https://github.com/psiberx/cp2077-tweak-xl/releases), [ArchiveXL](https://github.com/psiberx/cp2077-archive-xl/releases) и [redscript](https://github.com/jac3km4/redscript/releases). Для выдачи деки через консоль понадобится [Cyber Engine Tweaks (CET)](https://github.com/maximegmd/CyberEngineTweaks/releases).

1. Закройте игру.
2. Скопируйте папки `archive` и `r6` из репозитория в корневую папку игры, объединив их с существующими.
3. Запустите игру и загрузите сохранение. Откройте консоль CET и выполните:

   ```lua
   Game.AddToInventory("Items.SongOfDistress", 1)
   ```

4. Установите **Song of Distress** у рипера в слот операционной системы.

## Исходники

- [Записи деки и слотов](r6/tweaks/SongOfDistress) для TweakXL.
- [Скрипты мода](r6/scripts/SongOfDistress) для обработки слотов, RAM и субтитров.
- [Иконки, атлас и локализация](assets/wolvenkit) для WolvenKit. Готовый архив находится в [archive/pc/mod](archive/pc/mod).

WolvenKit нужен для редактирования и сборки ресурсов. Для установки готового архива он не требуется.

## Спецификация

[Русский](docs/SPECS_RU.md) · [English](docs/SPECS.md) · [O‘zbekcha](docs/SPECS_UZ.md)

## Лицензия

[MIT](LICENSE)
