# Архитектура YandexTvPlatformServices 3.376.15

Пакет com.yandex.tv.services.platform работает с sharedUserId android.uid.system. В снимке процесс 1536 работает как system (TV 1002, 2129). Это отдельный процесс от com.yandex.tv.services (1005). Shared UID затрудняет отнесение сетевого трафика по UID к одному APK.

## Инициализация и состояние

PlatformServicesApplication связывает контроллеры с системными API. В PlatformServicesApplication.smali видны инициализация BrickController, ссылки на PackageManager и DevicePolicyManager, действие REQUEST_TIME_SYNC (719), обработка PACKAGE_CHANGED, PACKAGE_REMOVED и PACKAGE_REPLACED (1613–1631). В BrickController$registerHomePackageReceiver$1.smali:197 есть повторный вызов o(ZZ). SystemTimeController.java:212 динамически регистрирует приёмник TIME_SET. Эти регистрации дополняют статический список ниже.

* Модельные параметры лежат в assets. В magritte_config.json:121–126 секция платформы включает isForegroundAppListenerEnabledV1 и systemui.islandVolumeEnabled. Это исходные параметры сборки. PlatformServicesConfigsHolder$a.smali:3351–3380 проверяет наличие раздела пакета в поступившей конфигурации. Эффективные значения на ТВ неизвестны.
* defpackage/c6.java создаёт NameValueCache для SharedPreferences с именем brick в device-protected storage. AccessibilityServiceStateManager.java наблюдает URI enabled_accessibility_services через Settings.Secure. Это разные хранилища. Оснований считать pinHomeLauncher ключом Android Settings нет.
* BrickController отвечает за режим ограниченного интерфейса и за отдельное закрепление обычного HOME. BrickWrapperActivity.java:110–111,140 проверяет ActivityManager.getLockTaskModeState и может вызвать moveTaskToFront. NotificationService.java:73 читает runningAppProcesses. Эти вызовы сами по себе не доказывают запуск по кнопке HOME.
* По AndroidManifest.xml у BrickHomeActivity исходно enabled=false. В манифесте нет отдельного экрана выбора лаунчера. Для YandexAccessibilityService XML accessibility_service_config задаёт события com.yandex.tv.home, возможность читать окно и запрашивать фильтрацию клавиш. По TV 54–66 эта служба не числится подключённой. Файл класса с таким именем в разобранном DEX не найден. Декларация не подтверждает работоспособность.

## Компоненты из AndroidManifest.xml

Приведены явные атрибуты. Прочерк означает отсутствие атрибута. Столбец действий содержит только action, без категорий и данных.

Тип | Класс | enabled | exported | Разрешение | Authority или действия
---|---|---|---|---|---
service | com.yandex.tv.services.platform.TvHdmiService | true | false | — | —
provider | com.yandex.tv.services.platform.SourceInfoProvider | true | true | yandex.tv.permission.ACCESS_TV_SOURCE | com.yandex.tv.services.platform.source_info
service | com.yandex.tv.services.platform.NotificationService | true | true | android.permission.BIND_NOTIFICATION_LISTENER_SERVICE | android.service.notification.NotificationListenerService
service | com.yandex.vqe_service.VqeService | — | true | com.yandex.tv.permission.BIND_VQE_SERVICE | com.yandex.tv.action.BIND_VQE_SERVICE
activity | com.yandex.tv.services.platform.brick.BrickWrapperActivity | — | false | — | —
activity | com.yandex.tv.services.platform.brick.BrickHomeActivity | false | true | — | android.intent.action.MAIN
receiver | com.yandex.tv.services.platform.brick.BrickDeviceAdminReceiver | — | true | android.permission.BIND_DEVICE_ADMIN | android.app.action.DEVICE_ADMIN_ENABLED, android.app.action.LOCK_TASK_ENTERING, android.app.action.LOCK_TASK_EXITING
provider | com.yandex.tv.services.platform.brick.BrickProvider | — | true | чтение и запись com.yandex.tv.permission.ACCESS_BRICK_PROVIDER | com.yandex.tv.services.platform.brick
service | com.yandex.tv.services.platform.mediamanager.MediaManagerService | — | true | com.yandex.tv.permission.BIND_MEDIA_MANAGER_SERVICE | com.yandex.tv.action.BIND_MEDIA_MANAGER_SERVICE
activity | com.yandex.tv.common.metrica.components.ClearDataActivity | — | — | — | —
service | com.yandex.tv.services.platform.accessibility.YandexAccessibilityService | — | true | android.permission.BIND_ACCESSIBILITY_SERVICE | android.accessibilityservice.AccessibilityService
provider | androidx.startup.InitializationProvider | — | false | — | com.yandex.tv.services.platform.androidx-startup
receiver | androidx.profileinstaller.ProfileInstallReceiver | true | true | android.permission.DUMP | androidx.profileinstaller.action.INSTALL_PROFILE, androidx.profileinstaller.action.SKIP_FILE, androidx.profileinstaller.action.SAVE_PROFILE, androidx.profileinstaller.action.BENCHMARK_OPERATION
provider | ru.noties.jlatexmath.JLatexMathInitProvider | — | false | — | com.yandex.tv.services.platform.jlatexmathinitprovider

## Запрошенные разрешения (54)

Наличие uses-permission не гарантирует выдачу. Например, POST_NOTIFICATIONS как отдельное разрешение времени исполнения появилось после Android 11.

- android.permission.SET_TIME
- android.permission.ACCESS_NOTIFICATIONS
- android.permission.WRITE_SETTINGS
- android.permission.WRITE_SECURE_SETTINGS
- android.permission.GET_INTENT_SENDER_INTENT
- android.permission.QUERY_ALL_PACKAGES
- android.permission.GET_TASKS
- android.permission.PACKAGE_USAGE_STATS
- android.permission.MANAGE_DEVICE_ADMINS
- android.permission.MANAGE_PROFILE_AND_DEVICE_OWNERS
- android.permission.WAKE_LOCK
- com.yandex.devices.permission.PROVIDE_SDK2_SERVICE
- android.permission.MODIFY_AUDIO_SETTINGS
- android.permission.ACCESS_NETWORK_STATE
- android.permission.INTERNET
- android.permission.MANAGE_APP_OPS_MODES
- android.permission.REORDER_TASKS
- android.permission.BIND_ACCESSIBILITY_SERVICE
- com.yandex.tv.permission.START_BRICK_ACTIVITY
- com.yandex.tv.permission.ACCESS_BRICK_PROVIDER
- com.yandex.tv.permission.BIND_MEDIA_MANAGER_SERVICE
- com.yandex.tv.home.READ_RECENTS
- com.yandex.tv.alice.BIND_IOSDK_ALICE_SERVICE
- com.yandex.tv.permission.READ_ENVIRONMENT_INFO
- com.yandex.tv.permission.WAKE_UP_YANDEX_IO
- com.yandex.tv.permission.READ_CALLS_INFO
- com.yandex.tv.permission.PERMISSION_READ_ACCOUNT_INFO
- com.yandex.tv.permission.BIND_YANDEX_IO_CONFIG_SERVICE
- com.yandex.tv.permission.ACCESS_CRYPTOGRAPHY
- com.yandex.tv.permission.BIND_YANDEX_IO_REGISTRATION_SERVICE
- com.yandex.tv.permission.BIND_YANDEX_IO_TIMEZONE_SERVICE
- com.yandex.tv.permission.BIND_BLE_SERVICE
- com.yandex.tv.permission.BLE_SETUP
- com.yandex.tv.permission.ACCESS_RCU_SETUP
- com.yandex.tv.permission.READ_METADATA_INFO
- com.yandex.tv.permission.RECEIVE_CONTAINED_ACTION
- com.yandex.tv.permission.BIND_METRICA_SERVICE
- com.yandex.tv.permission.READ_METRICA_PROVIDER
- com.yandex.tv.permission.BIND_NOTIFICATION_SERVICE
- com.yandex.tv.permission.READ_LOGIN_ACTIVITY
- com.yandex.tv.permission.READ_CURRENT_ACCOUNT
- com.yandex.tv.permission.BIND_PASSPORT_SERVICE
- android.permission.ACCESS_COARSE_LOCATION
- android.permission.ACCESS_WIFI_STATE
- android.permission.CHANGE_WIFI_STATE
- android.permission.ACCESS_FINE_LOCATION
- android.permission.POST_NOTIFICATIONS
- com.android.providers.tv.permission.WRITE_EPG_DATA
- com.android.providers.tv.permission.READ_EPG_DATA
- com.yandex.tv.services.platform.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
- com.yandex.devices.feature.foregroundapp.RECEIVE
- com.yandex.tv.permission.BIND_WIFI_SERVICE
- com.yandex.devices.feature.bugreporter.COLLECT_BUG_REPORT
- com.yandex.tv.permission.BIND_VQE_SERVICE

## Собственные объявления permission

- com.yandex.tv.permission.REQUEST_TIME_SYNC (preinstalled|signature)
- com.yandex.tv.permission.BIND_VQE_SERVICE (preinstalled|signature)
- com.yandex.devices.feature.foregroundapp.RECEIVE (preinstalled|signature)
- com.yandex.tv.permission.ACCESS_BRICK_PROVIDER (preinstalled|signature)
- com.yandex.tv.permission.BIND_MEDIA_MANAGER_SERVICE (preinstalled|signature)
- com.yandex.tv.services.platform.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION (signature)
