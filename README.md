# ThermoNim

Нативное iOS-приложение на SwiftUI для наблюдения за доступными системными показателями iPhone. Базовая версия использует только публичные API, рассчитана на iOS 18+ и поддерживает iPhone 13 Pro.

## Возможности основы

- Battery level и battery state из `UIDevice`.
- Отдельный системный `thermalState` из `ProcessInfo` — это качественный статус теплового давления, не температура в градусах.
- История изменений thermal state, собранная только во время текущего запуска приложения.
- Подписка на доступные диагностические payload-ы `MetricKit`. iOS доставляет их периодически; отсутствие payload-а не заменяется фиктивными значениями.
- Экспериментальная оценка температуры отделена от системного thermal state. В текущей базовой версии она показывает «Недостаточно данных»: публичного API для чтения физической температуры iPhone нет, а непроверенная числовая оценка была бы вводящей в заблуждение.
- Тёмный адаптивный интерфейс с полупрозрачными material-карточками, градиентами и анимацией. На iOS 18 используется системный `ultraThinMaterial` в стилистике Liquid Glass без вызова API, доступного только на более новых версиях iOS.

## Структура

- `ThermoNim/Models` — модели состояния устройства, MetricKit и оценки.
- `ThermoNim/Monitoring` — подписка и чтение системных показателей.
- `ThermoNim/Services` — MetricKit и изолированный сервис оценки температуры.
- `ThermoNim/ViewModels` — подготовка данных для UI (MVVM).
- `ThermoNim/Views` — SwiftUI dashboard, карточки и график.

## Сборка в Xcode

1. Откройте `ThermoNim.xcodeproj` в Xcode 16 или новее на macOS.
2. Выберите схему **ThermoNim** и симулятор iPhone либо подключённый iPhone 13 Pro.
3. Для запуска на устройстве выберите свою Team в Signing & Capabilities. Для симулятора подпись не нужна.
4. Нажмите **Run** (`⌘R`). Минимальная версия приложения — iOS 18.0.

CLI-сборка симулятора:

```sh
xcodebuild -project ThermoNim.xcodeproj \
  -scheme ThermoNim \
  -sdk iphonesimulator \
  -configuration Debug \
  CODE_SIGNING_ALLOWED=NO build
```

## GitHub Actions

Workflow `.github/workflows/ios.yml` запускает сборку для iOS Simulator на macOS при push и pull request. Отдельные секреты для сборки симулятора не требуются.

## Ограничения платформы

`ProcessInfo.thermalState` возвращает состояния `nominal`, `fair`, `serious` и `critical`, а не градусы. MetricKit также не является датчиком температуры и присылает диагностику с задержкой. Приложение не использует приватные API и не показывает демонстрационные показания.
