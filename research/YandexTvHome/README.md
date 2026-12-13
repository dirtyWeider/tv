# Исследование YandexTvHome · YNDX-00102

[Техническое заключение](REPORT.md) · [Что проверить на телевизоре](RECOMMENDATIONS.md) · [Проект Magritte Home](../../projects/MagritteHome/README.md)

**Локальный интерфейс без root реалистичен.** Для него не требуется воспроизводить сетевую ленту. Зависимость аппаратных функций от установленного штатного лаунчера и поведение кнопки HOME оцениваются отдельно.

Это частичное исследование по снимку телевизора и двум соседним APK. Лимит передачи 32 МиБ не позволил прочитать Home и Services. Подробности, версии и правила оценки приведены в заключении.

## Навигация

Тема | Материалы
---|---
Устройство системы | [Архитектура и запуск](ARCHITECTURE.md) · [Манифесты](MANIFEST.md) · [Компоненты](COMPONENTS.md) · [CSV](components.csv)
Главный экран | [Экран и локальная история](HOME_SCREEN.md) · [Конфигурация](CONFIGURATION.md) · [Реклама и рекомендации](ADVERTISING.md)
Связи | [Службы](DEPENDENCIES.md) · [CSV](dependencies.csv) · [Аппаратные функции](HARDWARE_INTEGRATION.md)
Данные | [Сеть и UniFi](NETWORK.md) · [Домены CSV](domains.csv) · [Приватность](PRIVACY.md)
Проверка | [Производительность](PERFORMANCE.md) · [Совместимость](LAUNCHER_COMPATIBILITY.md) · [Скрипт macOS](collect-home-diagnostics.sh)

Схемы архитектуры и запуска встроены в [разбор архитектуры](ARCHITECTURE.md). Исходники Mermaid собраны в [каталоге диаграмм](diagrams/).

## Службы

```mermaid
flowchart TD
  H["Home"] -->|TV 1832| A["IO SDK • Alice"]
  H -->|TV 1853| C["IO SDK • Config"]
  H -->|TV 1865| I["IO SDK • IoCom"]
  H -->|TV 2139| M["Services • Metrica"]
  H -->|TV 2169| N["Services • Notifications"]
  H -->|TV 2187| P["Services • PolicyManager"]
  Platform["Platform"] -->|TV 1835| C
  Platform -->|TV 1838| A
  Platform -->|TV 2196| M
  IO["IO SDK"] -->|TV 2175| V["Platform • VqeService"]
  Platform -.->|поиск HOME в коде| H

```

## Аппаратные функции

```mermaid
flowchart LR
  CEC["CEC • смена входа"] --> Listener["Platform • TvHdmiService"]
  TIF["TvInputManager"] -->|список входов| Listener
  Vendor["DroidLogic HDMI 1–3"] --> TIF
  Listener -->|порт найден| Play["TV_SOURCE_PLAYBACK"]
  Play -.-> Unknown["Обработчик не установлен исследованием"]
  Provider["SourceInfoProvider"] -->|только данные HDMI| Cursor["MatrixCursor"]
  Media["MediaManagerService"] --> Audio["AudioManager"]
  Media --> Sessions["MediaSessionManager"]
  Timer["Settings • таймер"] --> Alarm["AlarmManager"]
  Alarm --> Receiver["SleepBroadcastReceiver"]
  Receiver -.-> Power["Попытка события питания"]

```
