# Межпроцессные зависимости

**ПОДТВЕРЖДЕНО.** В снимке Home выступает клиентом шести служб в двух пакетах. Отдельно Platform ищет штатную домашнюю активность. Это обратное направление. Вызов Home → Platform по представленным записям не доказан.

TV — строки tv-full-report.txt. P — исходники JADX относительно com/yandex/tv/services/platform. В таблице приведены привязки Android, перечень соседних компонентов и статический вызов. Назначения по именам служб и последствия отказа имеют статус ГИПОТЕЗА. Содержимое Binder-транзакций и необходимость служб для запуска Home неизвестны. Для нового локального меню ни одна из шести привязок не требуется по проекту. Это не результат удаления пакетов.

[Полная таблица CSV](dependencies.csv) · [Схема связей](diagrams/dependencies.mmd) · [Аппаратные цепочки](HARDWARE_INTEGRATION.md)

Клиент | Цель | Компонент | Источник | Статус связи | Риск | Альтернатива для нового меню
---|---|---|---|---|---|---
com.yandex.tv.home | com.yandex.io.sdk | YandexIoAliceService | TV 1832 | ПОДТВЕРЖДЕНО | Голосовые команды | Голосовой поиск при наличии обработчика
com.yandex.tv.home | com.yandex.io.sdk | YandexIoConfigService | TV 1853 | ПОДТВЕРЖДЕНО | Внешние настройки | Локальные предпочтения
com.yandex.tv.home | com.yandex.io.sdk | IoSdkIoComHostService | TV 1865 | ПОДТВЕРЖДЕНО | События IO SDK | Прямого аналога нет
com.yandex.tv.home | com.yandex.tv.services | MetricaService | TV 2139 | ПОДТВЕРЖДЕНО | Отчётность | Опустить
com.yandex.tv.home | com.yandex.tv.services | NotificationService | TV 2169 | ПОДТВЕРЖДЕНО | Сообщения OEM | NotificationManager для собственных сообщений
com.yandex.tv.home | com.yandex.tv.services | PolicyManagerService | TV 2187 | ПОДТВЕРЖДЕНО | Эффект неизвестен | Публичной замены не установлено
com.yandex.tv.services.platform | com.yandex.io.sdk | YandexIoConfigService | TV 1835 | ПОДТВЕРЖДЕНО | Внешние настройки | Нет прямой замены
com.yandex.tv.services.platform | com.yandex.io.sdk | YandexIoAliceService | TV 1838 | ПОДТВЕРЖДЕНО | Голосовые команды | Нет прямой замены
com.yandex.tv.services.platform | com.yandex.tv.services | MetricaService | TV 2196 | ПОДТВЕРЖДЕНО | Статистика | Для своего интерфейса опустить
com.yandex.io.sdk | com.yandex.tv.services.platform | VqeService | TV 2175 | ПОДТВЕРЖДЕНО | Качество голосового ввода | Нет прямой замены
Связь Home не установлена | com.yandex.tv.settings | SleepBroadcastReceiver | TV 122 | НЕДОСТАТОЧНО ДАННЫХ | Таймер сна | Штатное меню
Связь Home не установлена | com.android.tv.settings | AccessibilitySettingsActivity | TV 86,2963–2985 | НЕДОСТАТОЧНО ДАННЫХ | Ошибка закрытия экрана | Settings.ACTION_ACCESSIBILITY_SETTINGS при наличии
Связь Home не установлена | com.yandex.tv.alice | PerformUserActionsServiceImpl | TV 54–66,74 | НЕДОСТАТОЧНО ДАННЫХ | Служба в crashed | Ручная навигация
Связь Home не установлена | com.yandex.launcher.updaterapp | UpdateSource (тег) | TV 1010,2346–2348 | НЕДОСТАТОЧНО ДАННЫХ | Проверка обновлений | Хранить штатный механизм
Связь Home не установлена | com.yandex.devices.appstore | Пакет отключён | TV 79,144 | НЕДОСТАТОЧНО ДАННЫХ | Каталог OEM | Запуск уже установленных приложений
Связь Home не установлена | com.yandex.tv.daydream | Пакет отключён | TV 76,130 | НЕДОСТАТОЧНО ДАННЫХ | Заставка OEM | DreamService при поддержке
Связь Home не установлена | com.droidlogic.tvinput | Hdmi1–3InputService | TV 1545–1547 | НЕДОСТАТОЧНО ДАННЫХ | Маршрутизация HDMI | TvInputManager для списка
Связь Home не установлена | com.droidlogic.android.tv | DroidLogicLiveTv | TV 151,202 | НЕДОСТАТОЧНО ДАННЫХ | Просмотр ТВ | Штатное приложение ТВ
Связь Home не установлена | com.yandex.tv.live | YandexLiveTv | TV 142 | НЕДОСТАТОЧНО ДАННЫХ | Воспроизведение источников | Штатное меню
com.yandex.tv.services.platform | com.yandex.tv.home | BrickController.f | P/brick/BrickController.java:217–230 | ПОДТВЕРЖДЕНО | Нет единственного кандидата | Стандартный выбор HOME при доступности

## Проверка границ API

* **Binder и AIDL.** В P/mediamanager/MediaManagerService.java:20–21 onBind возвращает MediaManagerServiceBinder, реализацию Stub (MediaManagerServiceBinder.java:15). Манифест Platform:51–52,189 требует preinstalled или signature. Это не публичный API лаунчера. Ни наличие Stub, ни [привязка клиента](https://developer.android.com/develop/background-work/services/bound-services) не раскрывают аргументы прошлых вызовов.
* **ContentResolver.** В P/SourceInfoProvider.java:56–73 query возвращает сведения о портах. Клиент Home неизвестен. Запрошенное Platform разрешение READ_RECENTS (манифест:57) и список в P/recentmanager/RecentAppManager.java:20 не доказывают чтение истории из Home. [ContentProvider](https://developer.android.com/reference/android/content/ContentProvider).
* **Intent и Broadcast.** В P/TvHdmiService.java:78–81 вызван startActivity. Это запрос запуска экрана. В com/yandex/tv/settings/timer/SleepTimerPreference.java:61–76 таймер использует PendingIntent.getBroadcast. Это независимый путь к SleepBroadcastReceiver. В settings/cvteservice/CvteRemoteService.java:14–15,39–70 предусмотрено подключение к com.cvte.tv.api.impl. В TV 82–177 этого пакета нет, действующая связь не установлена.
* **Выбор и показ экрана.** TV 21–22,36–51 разделяют [роль HOME](https://developer.android.com/reference/android/app/role/RoleManager) и результат [разрешения PackageManager](https://developer.android.com/reference/android/content/pm/PackageManager). P/brick/BrickWrapperActivity.java:110–111 проверяет состояние задачи и вызывает [ActivityManager.moveTaskToFront](https://developer.android.com/reference/android/app/ActivityManager). Переход к задаче сам по себе не назначает роль. Связь с PolicyManagerService в TV 2187 не доказывает закрепление HOME со стороны Services. См. [первое исследование](../../LAUNCHER_COMPATIBILITY.md).
