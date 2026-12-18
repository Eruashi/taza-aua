# Taza Aua

**Вместо цифр AQI — ответ словами: можно ли сегодня гулять вашему ребёнку, маме или вам.**
iOS-приложение о качестве воздуха в Алматы. Команда Taza Aua: Балташ Жандос Маратулы (iOS-разработка), Акимжанова К. Е. (исследование и проверка). Университет «Туран», 2026.

## Все артефакты курса — https://eruashi.github.io/taza-aua/

| Артефакт | Ссылка |
|---|---|
| Рабочая тетрадь App Design Workbook (один файл, 65 стр.) | [docs/Taza_Aua_App_Design_Workbook.pdf](docs/Taza_Aua_App_Design_Workbook.pdf) |
| Кликабельный прототип | https://eruashi.github.io/taza-aua/prototype/ |
| Постер A3 для App Showcase | [docs/Taza_Aua_poster_A3.pdf](docs/Taza_Aua_poster_A3.pdf) |
| Питч: текст | https://eruashi.github.io/taza-aua/#pitch · [PDF](docs/Taza_Aua_Week14_App_Showcase.pdf) |
| Питч: видео показа (51 с) | [docs/video/Taza_Aua_demo.mp4](docs/video/Taza_Aua_demo.mp4) |
| Приложение | этот репозиторий |

## Как запустить
Открыть `TazaAua.xcodeproj` в Xcode 26, выбрать симулятор iPhone и нажать ⌘R.
UI-тесты: ⌘U (сценарии недель 10–13, аудит доступности, проверка исправлений).

Стек: SwiftUI, SwiftData, UserNotifications. Проект собирается из `project.yml` (XcodeGen).
Данные о воздухе в этой версии учебные; к запуску — посты РГП «Казгидромет».
