# Какие параметры получает платформа

**ПОДТВЕРЖДЕНО.** В YandexTvPlatformServices 3.376.15 есть отдельная секция com.yandex.tv.home. Из неё код Platform читает параметр записи недавних приложений. Это пример зависимости между пакетами через общую конфигурацию. Что читает сам Home, пока неизвестно.

Пути Java ниже заданы от каталога sources в выводе JADX для Platform, пути Smali — от smali в выводе Apktool. Номера относятся к [описанной сборке](REPORT.md).

## От файла до обработчика

1. В defpackage/z5.java:34 создаётся PlatformServicesConfigsHolder. Его вложенный класс a наследует vg и перечисляет 12 секций, включая Home, регион, IO SDK и платформу (com/yandex/tv/services/platform/config/PlatformServicesConfigsHolder.java:93,166–179,467–469). Общий раздел не означает, что все его ключи действуют на каждый процесс.
2. defpackage/gm.a():15–19 выбирает magritte_config.json для имени magritte после отдельных проверок других платформ (gm.smali:50–143). В defpackage/f3.java:35–58 ветка 2 открывает asset и разбирает JSON. В defpackage/g3.java:29–51 ветка 2 отбирает указанные разделы в ConfigsContainer. Ни путь на диске Home, ни содержимое его хранилища этим не определяются.
3. defpackage/qg.java:11–20 и vi0.java:8,20–30 создают объект DataStore с именем com.yandex.tv.services.platform.config в device-protected storage. При чтении vg.K() берёт сохранённую секцию, а при отсутствии использует значение из поставки (vg.java:34–65, yg.java:56–75). При наличии обоих источников PlatformServicesConfigsHolder.java:382–413 вызывает dh.b() для слияния. В defpackage/dh.java:37–57 вложенные объекты объединяются по ключам, остальные значения перезаписываются вторым объектом. Поэтому содержимое APK не является снимком настроек устройства.
4. vg.M():70–75 запускает корутину bh. В defpackage/bh.java:37–43 запрашиваются разделы через f81.a. В defpackage/f81.java:22–40 виден Binder-интерфейс IYandexIoConfigService. В sg.smali:62–103,306,346 проверяются имя и значение BackendConfig, присутствуют слияние и вызов vg.N. Проверка Smali важна, поскольку JADX не восстановил метод sg.i полностью. В TV 1835,1853 видны собственные привязки Platform и Home к YandexIoConfigService. Доступность Binder не доказывает успешную загрузку по сети.
5. В config/PlatformServicesConfigsHolder$a.smali:9392–9448 (от пакета com/yandex/tv/services/platform) обработчик N читает **recentViaTvProviderEnabled** из com.yandex.tv.home в D0. Метод x() возвращает это поле (Java:634–635,1040–1041). В app_heartbeat/RecentAppHeartbeatProcessor.java:53–80 после проверки исключений и LEANBACK_LAUNCHER значение x() выбирает запись через TV Provider или через com.yandex.tv.content.recents. В assets/magritte_config.json:225–250 этого ключа нет. Активная ветвь на телевизоре не измерена. Чтение записей интерфейсом Home не доказано.

## Что лежит в профиле модели

В таблице приведены значения из assets/magritte_config.json в Platform. Их наличие **ПОДТВЕРЖДЕНО**. Применение конкретной версией Home **ТРЕБУЕТ ПРОВЕРКИ**.

Строки | Параметры | Граница вывода
---|---|---
22–34, 50–51, 71–72 | rev-1 и rev-2, разные видеоролики мастера и названия пультов | В defpackage/w8.java:61–70 есть Magritte и MagritteRev2. Ни диагональ, ни наличие двух записей не устанавливают ревизию ТВ.
121–126, 178–202 | Наблюдатель переднего плана, индикация громкости, LED, профили усилителя | Эти секции расположены вне Home. Не переносить аппаратные параметры между моделями.
226–232 | checkSuwOfflineMode=false, sendRecentInHomeCarouselRequestEnabledDraft=true, noMainCarouselsCache=true, homeCardNumbersEnabled=true, homeVoiceControlsEnabled=true, getWillWatchCarouselInFeedEnabledV2=true, blackHomeBackground=true | Названия указывают на мастер настройки, ленту, голос и вид карточек. Из этих флагов нельзя заключить, что приложение совсем не имеет кеша или не работает без сети.
233–239 | sideMenu.isMenuOverContentEnabled и isProfileIconInsteadAliceEnabled, extendedDebugSupported для видеоплеера | Вложенные параметры профиля. Наличие пользовательского переключателя не установлено.
240–249 | nonblockingBackgroundInflater, defferCarouselDataIfScrolling, glideGlobalParams с двумя потоками дискового кеша, качеством 95 и множителями 0,2 | Это параметры, а не измерения памяти, частоты кадров или числа одновременно запущенных потоков.
251–254 | showBannersInDemoSources=false | Владелец секции — com.yandex.tv.demo. Это не глобальный выключатель рекламы.

**ГИПОТЕЗА.** В TV 1200–1214 зарегистрирован Yandex Remote 2. В packagedRemoteName (49–51) он указан для rev-1, а для rev-2 указан Yandex Remote 3. Сменный или дополнительно сопряжённый пульт не позволяет точно определить ревизию телевизора.

## Регион, HOME и персонализация

В brick/a.java:83 регион MENA участвует в ветвлении контроллера Platform. В config/PlatformServicesConfigsHolder$a.smali:4589–4635 значение pinHomeLauncher относится к разделу Platform. Отдельно разобранный [механизм назначения HOME](../../LAUNCHER_COMPATIBILITY.md) не доказывает, что пользователь может менять этот параметр. Признаков документированного ключа Android Settings для него нет. Региональные различия содержимого самой ленты — **НЕДОСТАТОЧНО ДАННЫХ**.

Пользовательские возможности разобраны в [разделе о рекомендациях](ADVERTISING.md). Для автономного интерфейса разумно хранить избранное, фон и порядок плиток в собственной области приложения. Доступ к кешу Home для этого не требуется.
