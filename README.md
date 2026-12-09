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

## Архив и подписанный IPA для устройства (без локального Mac)

Схема `ThermoNim-Device` использует отдельную конфигурацию `Release-Device` (только `iphoneos`). Workflow `.github/workflows/ios-archive.yml` запускается вручную в GitHub Actions на macOS runner, архивирует приложение, экспортирует **подписанный Ad Hoc IPA**, проверяет подпись и сохраняет `.ipa` вместе с `.xcarchive` как артефакт на 30 дней. Существующий workflow симулятора не нужен для этой процедуры и не заменяется им.

### Что требуется от владельца Apple Developer Team

1. Активное членство **Apple Developer Program** и Team ID.
2. Сертификат **Apple Distribution** с закрытым ключом, экспортированный в `.p12`, и пароль этого файла. Сертификат должен быть действителен и принадлежать указанной Team. Если у вас нет готового `.p12` и нет Mac, пару ключей и CSR можно создать OpenSSL на любой ОС, загрузить CSR в Apple Developer portal для выпуска Apple Distribution certificate, а скачанный сертификат упаковать с закрытым ключом через `openssl pkcs12 -export`. Закрытый ключ нельзя передавать или коммитить; в Actions добавляется только защищённый паролем `.p12`.
3. **Ad Hoc provisioning profile** для Bundle ID `app.thermonim.ThermoNim` (или совместимый wildcard profile), созданный этой Team и содержащий UDID всех устройств, на которые планируется установка. Профиль должен быть действителен и включать нужные capabilities приложения.
4. Добавьте в **Settings → Secrets and variables → Actions → New repository secret** следующие secrets:
   - `APPLE_TEAM_ID` — Team ID из Apple Developer account.
   - `IOS_DISTRIBUTION_P12_BASE64` — содержимое `.p12`, закодированное Base64 одной строкой.
   - `IOS_DISTRIBUTION_P12_PASSWORD` — пароль, заданный при экспорте `.p12`.
   - `IOS_ADHOC_PROFILE_BASE64` — файл `.mobileprovision`, закодированный Base64 одной строкой.

Пример создания CSR без Mac (подставьте свой email; приватный ключ храните в защищённом месте):

```sh
openssl genrsa -out AppleDistribution.key 2048
openssl req -new -key AppleDistribution.key -out AppleDistribution.csr -subj "/emailAddress=you@example.com/CN=ThermoNim Apple Distribution"
# Загрузите CSR в Apple Developer portal и скачайте выпущенный .cer
openssl x509 -inform DER -in apple_distribution.cer -out AppleDistribution.pem
openssl pkcs12 -export -inkey AppleDistribution.key -in AppleDistribution.pem -out AppleDistribution.p12 -name "Apple Distribution"
```

Закодировать `.p12` и профиль можно на любой ОС с Python 3 (локальный Mac для сборки не нужен):

```sh
python3 -c 'import base64,sys; print(base64.b64encode(open(sys.argv[1], "rb").read()).decode())' Distribution.p12
python3 -c 'import base64,sys; print(base64.b64encode(open(sys.argv[1], "rb").read()).decode())' ThermoNim-AdHoc.mobileprovision
```

Добавляйте в Secrets только вывод Base64 и пароль `.p12`. Не коммитьте сертификат, provisioning profile, приватный ключ или пароли в Git. Workflow проверяет Team ID, Bundle ID, наличие зарегистрированных устройств и сертификата Distribution; временный keychain и signing-файлы удаляются после выполнения.

### Запуск и установка

После добавления workflow в default branch он станет доступен в **Actions → iOS Archive and Ad Hoc IPA → Run workflow**; при ручном запуске можно выбрать ветку с нужным коммитом. После успешного запуска скачайте артефакт `ThermoNim-Ad-Hoc-iOS-*`: внутри будут подписанный `.ipa` и `.xcarchive`. IPA можно передать стороннему sideloading-инструменту, например совместимому с импортом Ad Hoc IPA. Установить его смогут только устройства, чьи UDID входят в использованный профиль. Для новых устройств профиль нужно обновить и повторно запустить workflow.

Без указанных secrets workflow завершится понятной ошибкой до подписи/экспорта. Неподписанный IPA не создаётся и не помечается как готовый к установке. Подпись Ad Hoc ограничена сроком действия сертификата и provisioning profile; это не публикация в App Store и не распространение для произвольных незарегистрированных устройств.
