# Архитектура вокруг YandexTvHome

**ПОДТВЕРЖДЕНО.** В tv-full-report.txt (далее TV) пакет Home имеет собственный процесс (993) и окно HomeActivity (1528). Во время снимка фокус у Projectivy (1498–1504). Существование канала окна и потребление памяти не означают, что Home в этот момент виден пользователю.

## Границы процессов

```mermaid
flowchart LR
  PM["Package Manager"] -->|"результат TV 38"| H["HomeActivity"]
  H --- HP["Процесс Home"]
  HP -->|"3 привязки"| I["IO SDK · Алиса, конфигурация, IO Com"]
  HP -->|"3 привязки"| S["Services · метрики, уведомления, политики"]
  HP -->|"ошибка на TV 2293–2294"| N["Запрос get_galleries"]
  P["Platform · BrickController"] -.->|"возможная политика HOME"| PM
  P2["Platform · учёт приложений"] -->|"вариант A"| T["TV Provider · Watch Next"]
  P2 -->|"вариант B"| R["OEM · recents"]
```

[Диаграмма в формате Mermaid](diagrams/architecture.mmd). Связи на схеме относятся к разным источникам. На сервере не подтверждено получение запроса. Для двух путей записи истории проверен код Platform, выбор ветки на телевизоре неизвестен.

| Граница | Доказательство | Чего установить нельзя |
|---|---|---|
| Home → com.yandex.io.sdk | TV 1832, 1853, 1865 показывают YandexIoAliceService, YandexIoConfigService, IoSdkIoComHostService | Какие методы интерфейсов вызваны, обязательность голосовой функции и конфигурации для старта |
| Home → com.yandex.tv.services | TV 2139, 2169, 2187 показывают MetricaService, NotificationService и PolicyManagerService | Содержание событий и конкретные решения службы политик |
| Platform → PackageManager | com/yandex/tv/services/platform/brick/BrickController.java:217–230, метод f ограничивает запрос MAIN/HOME пакетом Home и проверяет единственность кандидата. В BrickController.smali:3437–3675 метод o может задать постоянное предпочтение через DevicePolicyManager | Успех операции на телевизоре. Одноимённая по смыслу PolicyManagerService в другом процессе сама по себе не доказывает закрепление. [Разбор](../../LAUNCHER_COMPATIBILITY.md) |
| Home → клиент галерей | TV 993, 2284–2294, 2295–2329. В стеке видны NetworkRetryPolicyExecutor, планировщик Kotlin-корутин, RealCall и цепочка interceptor, включая CacheInterceptor и MetricaLoggingInterceptor | Версия библиотеки, попадание в кеш, объём телеметрии. Имена характерны для OkHttp, точный состав библиотек Home неизвестен |

## Порядок запуска

**ГИПОТЕЗА о порядке событий.** Ниже показан стандартный сценарий Android и отдельно наблюдения на ТВ. В журнале нет связанной трассы от физической кнопки до первого кадра. Точки входа Application, ContentProvider и методы onCreate, onNewIntent, onResume самого Home не исследованы. См. [жизненный цикл Activity](https://developer.android.com/guide/components/activities/activity-lifecycle) и [задачи Android](https://developer.android.com/guide/components/activities/tasks-and-back-stack).

```mermaid
sequenceDiagram
    participant U as Пользователь
    participant A as Android
    participant H as Home
    participant S as Внешние службы
    participant G as Сетевой клиент
    Note over U,H: Условная модель. Трассы холодного старта нет
    U->>A: HOME
    opt Системный выбор HOME
        A->>A: Выбор компонента MAIN + HOME
        Note over A,H: Снимок TV 38 указывает HomeActivity
        alt Новый процесс при обычном запуске
            A-->>H: Application и создание Activity
        else Есть подходящая задача
            A-->>H: Возможен возврат к существующему экрану
        end
    end
    Note over H,G: Наблюдения в процессе Home. Порядок относительно HOME неизвестен
    par TV 1832–2187
        H->>S: Активны шесть привязок
    and TV 2284–2294
        H->>G: get_galleries
        G-->>H: ConnectException
        H->>H: Запись error_screen_show для main
    end
```

[Исходник диаграммы запуска](diagrams/startup.mmd)

## Граница статического анализа

**НЕДОСТАТОЧНО ДАННЫХ.** Для Home и Services прямой разбор DEX и ресурсов заблокирован лимитом передачи файла. В частности, неизвестны нативные библиотеки, собственные assets, SharedPreferences, SQLite/Room, DataStore, WorkManager, JobScheduler и схема кешей Home. Нельзя переносить находки соседних APK на лаунчер. Следующий шаг при доступности оригинала — сопоставить классы Application и HomeActivity с манифестом, затем от точек жизненного цикла отдельно проследить привязки служб, создание UI, загрузку галерей, чтение локальных данных и фоновое планирование.
