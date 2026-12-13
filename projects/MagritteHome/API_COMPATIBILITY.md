# Публичные API Android 11

[К обзору](README.md) · [Функциональные ограничения](FEATURES.md)

**ПОДТВЕРЖДЕНО** документацией Android — перечисленные интерфейсы существуют в API 30. **ТРЕБУЕТ ПРОВЕРКИ** доступность конкретных обработчиков, полнота видимых объектов и поведение OEM. Отдельное разрешение базового профиля — ACCESS_NETWORK_STATE для индикатора сети. При его отсутствии показывать «Неизвестно».

## Запуск и выбор HOME

- Для обычного TV-приложения объявить отдельный фильтр MAIN + LEANBACK_LAUNCHER, баннер, поддержку leanback и отсутствие обязательного сенсорного ввода. Экспортировать только необходимую точку входа. [Требования Android TV](https://developer.android.com/training/tv/start/start)
- Для варианта с поддержкой HOME добавить отдельный фильтр MAIN + HOME + DEFAULT. Сначала проверить [RoleManager.isRoleAvailable и isRoleHeld](https://developer.android.com/reference/android/app/role/RoleManager) для ROLE_HOME. Запрашивать выбор через createRequestRoleIntent только по инициативе пользователя. Дополнительный путь — [Settings.ACTION_HOME_SETTINGS](https://developer.android.com/reference/android/provider/Settings#ACTION_HOME_SETTINGS), если действие разрешается.
- Оценивать три результата раздельно — держатель роли, разрешение MAIN/HOME и итог фактического нажатия кнопки. Причина такого разделения приведена в [анализе Platform](../../LAUNCHER_COMPATIBILITY.md). [KeyEvent.KEYCODE_HOME](https://developer.android.com/reference/android/view/KeyEvent#KEYCODE_HOME) обрабатывает система. Перехват HOME не входит в архитектуру.

## Каталог и хранение

- [PackageManager.queryIntentActivities](https://developer.android.com/reference/android/content/pm/PackageManager) с ACTION_MAIN и поочерёдно CATEGORY_LEANBACK_LAUNCHER, CATEGORY_LAUNCHER, флаги 0. Не отбрасывать программы без DEFAULT. В манифесте указать точные [queries для нужных интентов](https://developer.android.com/training/package-visibility/declaring). Исключить собственный компонент и недоступные точки входа. Режим не предоставляет инвентарь скрытых системных пакетов.
- Для мобильных точек входа использовать [Intent.makeMainActivity](https://developer.android.com/reference/android/content/Intent#makeMainActivity(android.content.ComponentName)). Для TV формировать явный MAIN + LEANBACK_LAUNCHER с выбранным компонентом. При удалении или запрете обработать ActivityNotFoundException и SecurityException, затем обновить каталог. Для системных ярлыков использовать [Settings.ACTION_SETTINGS и ACTION_WIFI_SETTINGS](https://developer.android.com/reference/android/provider/Settings). Учитывать видимость обработчиков при предварительной проверке.
- [ActivityManager.getRecentTasks](https://developer.android.com/reference/android/app/ActivityManager#getRecentTasks(int,%20int)) ограничен для обычных приложений. Хранить только локальные запуски с согласия владельца. Не требовать доступа к UsageStatsManager.
- Фон выбирать через [ACTION_OPEN_DOCUMENT](https://developer.android.com/training/data-storage/shared/documents-files) с MIME image/*. Сохранять выданный доступ чтения URI только при поддержке. Для автономности хранить ограниченную по размеру локальную копию в закрытом каталоге. При смене удалять прежнюю копию и освобождать ненужные разрешения URI.

## Пульт, дисплей и соединение

- [Навигация Android TV](https://developer.android.com/training/tv/get-started/navigation) — стандартный фокус View, nextFocus при неоднозначных переходах, DPAD_CENTER и ENTER через обработчик клика. При уже сопряжённом пульте приложение не сканирует устройства Bluetooth.
- [WindowManager.getCurrentWindowMetrics](https://developer.android.com/reference/android/view/WindowManager#getCurrentWindowMetrics()) определяет размер текущего окна. Учитывать отступы. Сравнить с [Display.Mode](https://developer.android.com/reference/android/view/Display.Mode), не менять видеорежим. Из показаний TV 1486 неизвестно, доступна ли отрисовка 2160p для приложения.
- [TextClock](https://developer.android.com/reference/android/widget/TextClock) следует системному формату. [ConnectivityManager.registerDefaultNetworkCallback](https://developer.android.com/reference/android/net/ConnectivityManager) и [NetworkCapabilities](https://developer.android.com/reference/android/net/NetworkCapabilities) дают транспорт и NET_CAPABILITY_VALIDATED. Без этой отметки показывать «Интернет не подтверждён». В исходной сети есть ошибки отдельных доменов, см. [сетевой отчёт](../../NETWORK.md). При остановке экрана вызвать unregisterNetworkCallback для зарегистрированного объекта.

## HDMI

1. Проверить наличие FEATURE_LIVE_TV и доступность [TvInputManager.getTvInputList](https://developer.android.com/reference/android/media/tv/TvInputManager). Выбрать [TvInputInfo.TYPE_HDMI](https://developer.android.com/reference/android/media/tv/TvInputInfo) с isPassthroughInput(), отфильтровать скрытые, прочитать loadLabel и текущее состояние. Не определять число портов по именам классов.
2. При выборе входа построить URI через [TvContract.buildChannelUriForPassthroughInput](https://developer.android.com/reference/android/media/tv/TvContract#buildChannelUriForPassthroughInput(java.lang.String)). Предложить ACTION_VIEW только при наличии доступного обработчика с учётом видимости интентов. Обработать ошибку запуска.
3. Критерий успеха — изображение и звук с выбранного источника по ручной проверке. Возврат из startActivity подтверждает только принятие запроса. Для отсутствующего маршрута оставить подсказку по штатному выбору входов. Программное управление CEC, ARC и HDCP в эту схему не входит.
