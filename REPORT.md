# YNDX-00102 · magritte · техническое заключение

**Наиболее вероятная причина возврата к Яндексу — постоянное системное назначение HOME.** Оно предусмотрено в YandexTvPlatformServices 3.376.15 и имеет приоритет над сохранённым выбором пользователя в стандартном Android 11. Активность этого правила на данном телевизоре пока не доказана. Надёжный вариант сейчас — пользоваться Projectivy как запускаемым приложением, сохраняя системный HOME.

## Итоги по степени уверенности

Вывод | Основание | Что остаётся неизвестным
---|---|---
Projectivy работает, роль и предпочтение сохранены, resolver выбирает Яндекс | TV 21–22,36–51,70,1498–1504 | Команда исходного запроса и трасса физической кнопки
В APK реализовано закрепление com.yandex.tv.home при обычной работе | BrickController.d → o → i/f → DevicePolicyManager.addPersistentPreferredActivity. pinHomeLauncher исходно true. См. LAUNCHER_COMPATIBILITY.md | Реальные параметры, активный администратор и применённое правило
Падение OEM-экрана вызвано снятием незарегистрированного приёмника | TV 2963–2985, TvSettingsActivity.java:185,254 в com.android.tv.settings | Почему экран закрывался и почему регистрация отсутствовала
Есть локальная передача метрик и код событий | TV 2196, PlatformServicesApplication.smali:381–495, SystemTimeController.java:221–223 | Что дошло до внешнего сервера
Есть отказы соединений процессов обновления, Home и IO SDK на loopback | TV 993,1004,1010,2293–2294,2346–2348,2754–2813 | Причина подстановки адреса и влияние на конкретные обновления

Сбой настроек и выбор HOME относятся к разным путям выполнения. Сетевые ошибки могут мешать получению конфигураций и обновлений. Причинной связи с закреплением HOME или исключением unregisterReceiver не установлено.

## Исходные данные и проверка

Модель и кодовое имя указаны владельцем. TV означает строки tv-full-report.txt, начиная с 1. TV 1–5 содержит дату 13 декабря 2026 года, 11:45:30 MSK, Android 11 и RD2A.211001.002.5000001922 dev-keys. TV 101 указывает на /system/priv-app/YandexTvPlatformServices/YandexTvPlatformServices.apk. Пакет совпадает с вложением. Хеш установленного APK в снимке отсутствует, поэтому тождество версии и бинарного файла требует проверки.

SHA-256 до и после исследования совпадают.

* YandexTvPlatformServices.apk — `c695e89991ca233619d9645cbbd432574f136c72dcd9ec48c171e2821cd60f27`
* tv-full-report.txt — `5b83b74d2c762fbe0bc6efee340b8585031d83005d49f871ea346e61f7354c13`

AAPT2 dump badging показывает com.yandex.tv.services.platform, versionName 3.376.15, versionCode 67552, minSdk 28, targetSdk 32, compileSdk 36. API 30 удовлетворяет минимуму этого APK. Это не проверка совместимости другого приложения. APKSigner verify подтвердил v3 и одного подписанта CN=Yandex, OU=Yandex.TV. SHA-256 сертификата `acac58bff17d4ca4b3927dd6f8a1e71ca89e825bbe50616b76e9e11753bfefb4`. Проверка подписи не доказывает совпадение с ключом установленной прошивки.

## Метод и границы

Работа велась на копиях в work. Использованы OpenJDK 21, JADX CLI 1.5.1, Apktool 2.11.1, AAPT2 2.19-10229193 и APKSigner 0.9 из Android Build Tools 34, Python 3.12.14. Воспроизведение основных шагов в отдельном каталоге с инструментами в PATH и копией app.apk показано ниже.

```bash
aapt2 dump badging app.apk
aapt2 dump xmltree app.apk --file AndroidManifest.xml
apksigner verify -v --print-certs app.apk
apktool d -r -o dex app.apk
jadx -j 4 -d j app.apk
```

Полный Apktool decode завершился ошибкой обработки таблицы ресурсов. Повторный запуск с -r успешно разобрал classes.dex в smali. Манифест прочитан AAPT2 и JADX, таблицы компонентов и разрешений извлечены Python из XML JADX. JADX сообщил две ошибки типов в defpackage/q3.java и uc0.java. Отдельные методы, включая BrickController.o, представлены неполным псевдокодом. Ключевые вызовы и ветвления проверены по smali. Номера строк кода относятся к этой декомпиляции, кроме явно указанных строк Android-стека и AOSP. Базовые пути — j/sources/com/yandex/tv/services/platform, dex/smali/com/yandex/tv/services/platform и j/resources.

Телевизор и шлюз не подключались. Исходные APK Projectivy, TvSettings, YandexTvServices и OEM framework не предоставлены. Изменений на ТВ или UDM Pro не выполнялось. Проверены синтаксис Bash и работа сбора с имитацией ADB в Linux. Реальный запуск на macOS и поведение конкретной прошивки не проверены.

## Материалы

* [Архитектура и все 54 запроса разрешений](ARCHITECTURE.md)
* [Зависимости и границы процессов](DEPENDENCIES.md)
* [Путь выбора HOME, стек сбоя и ссылки на Android API и AOSP](LAUNCHER_COMPATIBILITY.md)
* [Адреса, телеметрия и DNS на UDM Pro](NETWORK.md)
* [Решения и интерпретация диагностики](RECOMMENDATIONS.md)
* [Сбор диагностики для macOS](collect-diagnostics.sh)
