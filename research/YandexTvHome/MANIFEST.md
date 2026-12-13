# Что известно о манифестах

**НЕДОСТАТОЧНО ДАННЫХ для AndroidManifest.xml самого Home.** Файл YandexTvHome.apk не прошёл лимит передачи 32 МиБ. В TV (номер строки tv-full-report.txt) зарегистрирован пакет com.yandex.tv.home в /system/app (141), а resolver выбирает .HomeActivity (36–38). В списке кандидатов есть этот же компонент (46). Категории в TV 49–51 относятся к записи предпочтения Projectivy. Переносить их в реконструкцию манифеста Home нельзя.

У Home неизвестны версия, SDK, класс Application, атрибуты задачи, разрешения, набор фильтров, providers, receivers, services, параметры резервирования и сетевой политики. У Services та же проблема передачи. В [таблице компонентов](components.csv) у этих пакетов отражены только наблюдения из TV.

## Манифесты соседних пакетов

Номера ниже относятся к декодированному JADX 1.5.1 файлу resources/AndroidManifest.xml в соответствующем APK.

| Пакет | ПОДТВЕРЖДЕНО | Граница вывода |
|---|---|---|
| com.yandex.tv.services.platform | Строки 96–105 задают PlatformServicesApplication, persistent=true и network_security_config_common. В 153–165 у BrickHomeActivity есть MAIN/HOME и enabled=false. | Это самостоятельная Activity платформы. Нельзя приписывать её параметры HomeActivity. |
| com.yandex.tv.services.platform | В 57 запрашивается com.yandex.tv.home.READ_RECENTS. В 109–118 объявлены внутренний TvHdmiService и SourceInfoProvider с разрешением yandex.tv.permission.ACCESS_TV_SOURCE. | Имя разрешения не устанавливает владельца конкретного провайдера и не подтверждает выдачу доступа. [Полный перечень прав платформы](../../ARCHITECTURE.md). |
| com.yandex.tv.settings | В 3–20 указаны sharedUserId android.uid.system, minSdk=targetSdk=30, один uses-permission READ_PRIVILEGED_PHONE_STATE. В 21–28 нет android:name для Application. | По одному манифесту неизвестен полный набор прав общего UID. |
| com.yandex.tv.settings | В 29–172 объявлены 13 экранов и один приёмник. Фильтра HOME нет. | Это отдельный пакет от com.android.tv.settings (TV 86,122). В TV 2965 сбой зарегистрирован в последнем. |

Справка Android о [декларациях компонентов](https://developer.android.com/guide/topics/manifest/manifest-intro) и [разрешении интентов](https://developer.android.com/guide/components/intents-filters).
