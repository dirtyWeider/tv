# Яндекс ТВ YNDX-00102 (magritte)

Исследование выбора HOME, совместимости Projectivy Launcher и сетевой активности YandexTvPlatformServices 3.376.15 на Android 11.

## Домашний экран и аппаратные функции

- [Исследование YandexTvHome](research/YandexTvHome/README.md) по журналу устройства и коду Platform и Settings. Прямой анализ двух крупных APK пока не выполнен.
- [Матрица аппаратных функций](research/YandexTvHome/HARDWARE_INTEGRATION.md) и [проверка производительности](research/YandexTvHome/PERFORMANCE.md).
- [Концепция Magritte Home](projects/MagritteHome/README.md) для Android 11 без root.

## Первое исследование YandexTvPlatformServices

**[Скачать архив первого исследования](./magritte-report.zip?raw=true)**

- [Техническое заключение](REPORT.md)
- [Выбор HOME и сбой специальных возможностей](LAUNCHER_COMPATIBILITY.md)
- [Рекомендации и инструкция по диагностике](RECOMMENDATIONS.md)
- [Архитектура и разрешения](ARCHITECTURE.md)
- [Зависимости компонентов](DEPENDENCIES.md)
- [Сеть и приватность](NETWORK.md)
- [Скрипт диагностики для macOS](collect-diagnostics.sh)

Скрипт читает состояние через ADB. Перед публикацией результатов проверьте журнал на наличие личных данных. Исходный журнал телевизора и APK в репозиторий не включены.

