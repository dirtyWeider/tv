# Связи компонентов

TV — строки исходного отчёта. Binding означает локальное соединение Android между клиентом и службой. Направление дано от клиента к службе.

Компоненты | Связь и доказательство | Что учитывать
---|---|---
Platform → com.yandex.io.sdk | YandexIoConfigService и YandexIoAliceService, TV 1835,1838 | Доступны внешние для APK конфигурация и интеграция с голосовым помощником. Конкретное значение pinHomeLauncher в дампе отсутствует.
com.yandex.io.sdk → Platform | VqeService, TV 2098,2175. В magritte_config.json:139–146 есть параметры аудио и VQE | Изменение платформенных служб может затронуть обработку звука.
Platform → com.yandex.tv.services | MetricaService, TV 1925,2196 | Возможна передача событий другому процессу. В том же пакете работает KeyEventInterceptorService (54–64,121).
Platform → MediaManagerService | TV 2010,2157. NotificationService присутствует в TV 2122–2132 | Медиаслужба и слушатель уведомлений работают в системном процессе платформенного пакета.
Platform → com.yandex.tv.home | PackageManager в BrickController.f, разрешение READ_RECENTS, RecentAppManager.smali. TV 141 подтверждает установку | К HOME привязаны также недавние приложения. Подмена пакета может нарушить эти связи.
Platform → Android TV | TvHdmiService, SourceInfoProvider, hdmisource, screensettings, timecontroller. См. манифест и соответствующие каталоги | Нельзя считать пакет изолированным обработчиком кнопки. Прямое управление всеми функциями CEC, Bluetooth или декодером из него не установлено.
com.android.tv.settings и com.yandex.tv.settings | Разные APK, TV 86,122. FallbackHome первого входил в список кандидатов (48) | Падение локализовано в первом. Обновление второго не заменяет его код.
Projectivy | /data/app, TV 91. Активность и фокус TV 70,1498 | Прямой зависимости Platform от Projectivy не установлено.

## Библиотеки и системные интерфейсы

В дереве JADX есть AndroidX, Kotlin, okhttp3, классы com.yandex.tv.services.metrica и KLogger. В AndroidManifest.xml объявлены InitializationProvider, ProfileInstallReceiver и JLatexMathInitProvider. androidx.window.extensions и androidx.window.sidecar помечены required=false. В ZIP присутствует libdatastore_shared_counter.so для arm64-v8a, armeabi-v7a, x86 и x86_64, а также схемы configs.proto, backend_config.proto и binder.proto. Наличие библиотеки или схемы не устанавливает протокол конкретного соединения.

Среди запросов прав есть управление временем, настройками, пакетами и аудио, доступ к сети, местоположению и EPG. Группа разрешений Яндекса относится к аккаунту, Passport, BLE, пульту, конфигурации, метрикам и уведомлениям. Полный список в ARCHITECTURE.md. Для BrickProvider отдельно заданы readPermission и writePermission com.yandex.tv.permission.ACCESS_BRICK_PROVIDER (AndroidManifest.xml). Список разрешений не заменяет проверку фактических привязок.
