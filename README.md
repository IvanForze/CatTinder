<p align="center">
  <img src="docs/app_icon_ios.png" width="96" alt="CatTinder icon" />
</p>

<h1 align="center">CatTinder</h1>

## 1. Описание приложения

Мобильное Flutter-приложение для просмотра случайных котов и каталога пород на основе [TheCatAPI](https://developers.thecatapi.com/). На главном экране пользователь оценивает котов свайпами или кнопками и может открыть карточку с подробностями о породе. На второй вкладке доступен каталог всех пород с поиском и детальной информацией.

## 2. Выполненный функционал

- **Главный экран (`Котики`):**
  - загрузка случайных котов (`/images/search?has_breeds=1`) с отображением фото и названия породы;
  - свайп вправо (лайк) и влево (пропуск) через `flutter_card_swiper`, а также кнопки лайк/пропуск с тем же результатом;
  - счётчик лайков в верхней панели;
  - защита от двойных свайпов и быстрых повторных нажатий (индексная проверка в `SwipeController` + cooldown 300 мс на кнопках);
  - тап по карточке открывает полноэкранный modal sheet с тем же фото и полной информацией о породе; закрытие и системный `Back` не меняют текущего кота и не сбрасывают счётчик.
- **Каталог пород (`Породы`):**
  - переключение через нижний tab bar с сохранением состояния обеих вкладок (`IndexedStack`);
  - загрузка списка пород (`/breeds`), локальный поиск по названию и стране, pull-to-refresh;
  - тап по породе открывает полноэкранный modal sheet с фото, описанием и характеристиками (происхождение, продолжительность жизни, вес, характер, шкалы 1–5).
- **Надёжность и конфигурация:**
  - `CAT_API_KEY` и `CAT_API_BASE_URL` передаются через `--dart-define` / `--dart-define-from-file` (`String.fromEnvironment`), `config.json` в `.gitignore`, в репозитории лежит `config.example.json`;
  - таймауты запросов 8 с в `Dio`, обработка отсутствия сети, HTTP-ошибок (401/403/429/5xx), пустого ответа, кота без породы, ошибок загрузки картинок (`CachedNetworkImage`) и ухода с экрана во время запроса (`mounted` / `_isDisposed`);
  - при ошибке показывается понятное сообщение и кнопка «Повторить», счётчик лайков и загруженный список пород сохраняются.
- **Дополнительно и оформление:**
  - собственная иконка приложения (Android + Android Adaptive Icon + iOS) через `flutter_launcher_icons`;
  - shimmer-скелетоны загрузки карточек, фото и списка пород;
  - расставлены метки `Semantics(identifier: ...)` и `Key(...)` (`cat_card`, `cat_breed_name`, `like_button`, `dislike_button`, `like_counter`, `breeds_tab`, `retry_button`).

## 3. Невыполненный функционал и известные проблемы

Неизвестных проблем и невыполненных требований нет.

## 4. Скриншоты и/или видео

<table>
  <tr>
    <th width="50%">Главный экран</th>
    <th width="50%">Детали кота</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/main_screen.png" width="100%" alt="Главный экран" /></td>
    <td align="center"><img src="docs/details_screen.png" width="100%" alt="Детали кота" /></td>
  </tr>
  <tr>
    <th width="50%">Каталог пород</th>
    <th width="50%">Состояние ошибки</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/breeds_screen.png" width="100%" alt="Каталог пород" /></td>
    <td align="center"><img src="docs/error_screen.png" width="100%" alt="Состояние ошибки" /></td>
  </tr>
</table>

## 5. APK

- Прямая ссылка на скачивание release APK: [app-release.apk (`v1.0.0`)](https://github.com/IvanForze/CatTinder/releases/download/v1.0.0/app-release.apk)
- Страница релиза: https://github.com/IvanForze/CatTinder/releases/tag/v1.0.0

## 6. Запуск и проверки

- **Flutter:** `3.50.1` (channel `stable`), **Dart:** `3.14.0`

### Конфигурация

Создайте локальный `config.json` на основе [config.example.json](config.example.json) (файл `config.json` добавлен в `.gitignore`):

```json
{
  "CAT_API_KEY": "YOUR_THECATAPI_KEY",
  "CAT_API_BASE_URL": "https://api.thecatapi.com/v1"
}
```

### Команды запуска и сборки

```bash
# Запуск с файлом конфигурации
flutter run --dart-define-from-file=config.json

# Запуск с явной передачей параметров
flutter run \
  --dart-define=CAT_API_KEY=YOUR_KEY \
  --dart-define=CAT_API_BASE_URL=https://api.thecatapi.com/v1

# Сборка release APK
flutter build apk --release --dart-define-from-file=config.json
```

### Выполненные проверки

- `dart format --output=none --set-exit-if-changed .` — без замечаний
- `flutter analyze` — `No issues found!`
- `flutter test` — 3/3 unit-тестов (`SwipeController`, `BreedsController`) пройдено
- Ручная проверка сценариев и ревью — см. [docs/quality_gates_and_review.md](docs/quality_gates_and_review.md)

## 7. Устройство приложения

Создается CatApiService который передается в два контроллера SwipeController и BreedsController, отвечающие за состояние экранов. Два экрана подписаны на эти контроллеры через ListenableBuilder и держатся в IndexedStack, чтобы при переключении страниц не сбрасывалось их состояние.

Как работает кнопка лайка: при свайпе или нажатии вызывается одна и та же функция SwipeController.handleSwipe() -> потом контроллер проверяет, что индекс совпадает с текущим, чтобы нельзя было дважды лайкнуть одного и того же кота, увеличивается счетчик лайков и перерисовывается кол-во лайков в topbar.

Запросы к API: все запросы идут через CatApiService, где используется Dio с выставленными таймаутами и своей обработкой ошибок, чтобы выводить понятные ошибки. Для всех UI элементов созданы skeleton лоадеры при загрузке данных, также происходит загрузка картинок и самих котов в ленте котов заранее.

Конфиг берется из файла config.json либо из переменных при запуске. 

## 8. Траектория и использование ИИ

- **Траектория:** с агентом.
- **Инструменты:** Antigravity (агент в IDE) использовался для генерации и рефакторинга UI-компонентов, контроллеров, моделей по схеме OpenAPI, настройки иконок. Постановка задач, выбор визуальных решений, проверка на устройстве/эмуляторе и ревью изменений выполнялись вручную.
- **Материалы процесса:** журнал quality gates и находок ревью — [docs/quality_gates_and_review.md](docs/quality_gates_and_review.md).
