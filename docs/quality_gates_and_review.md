# Quality Gates и журнал ревью

## Quality Gates

Перед коммитами и финальной сборкой проверялись:
1. Форматирование: `dart format .`
2. Статический анализ: `flutter analyze` (с `flutter_lints`)
3. Unit-тесты контроллеров: `flutter test`
4. Ручная проверка на устройстве/эмуляторе: свайпы и кнопки, быстрые нажатия, детали и `Back`, вкладка пород и поиск с клавиатурой, отключение сети, иконка и название приложения.
5. Сборка release APK: `flutter build apk --release --dart-define-from-file=config.json`

## Журнал проверок

| Commit | Проверка | Результат |
| --- | --- | --- |
| `18f2a4e` | `dart format .`, `flutter analyze`, `flutter test` (2 теста `SwipeController`) | Пройдено |
| `530d812` | `dart format .`, `flutter analyze`, `flutter test` (3 теста: `SwipeController` + `BreedsController`) | Пройдено |
| `af9dd18` | `flutter analyze`, ручная проверка скролла на вкладке пород | Пройдено |
| `16fb34d` | `dart format .`, `flutter analyze`, `flutter test`, визуальная проверка свайпов, модалов и клавиатуры | Пройдено |
| `3b0b906` | `dart format .`, `flutter analyze`, `flutter test` после реорганизации `lib/ui/` | Пройдено |
| `7d010fc` | `flutter pub get`, `dart run flutter_launcher_icons`, `dart format .`, `flutter analyze`, `flutter test` | Пройдено |

## Найденные ошибки и правки по итогам ревью

1. **Отсутствие разрешения `INTERNET` в release Android-манифесте (`7d010fc`).**
   В debug-сборке разрешение подставляется из `android/app/src/debug/AndroidManifest.xml`, но в `android/app/src/main/AndroidManifest.xml` его не было — release APK не смог бы делать сетевые запросы. Добавлено `<uses-permission android:name="android.permission.INTERNET" />`.
2. **Overflow при открытии клавиатуры в поиске пород и пустая полоса над клавиатурой (`16fb34d`).**
   Изначально нижний tab bar лежал внутри `Column` в `body` у `HomeScreen`, из-за чего клавиатура сдвигала его вверх, а вложенный `Scaffold` в `BreedsScreen` повторно вычитал высоту клавиатуры (оставалось `58.5px` и `RenderFlex overflow`). После переноса tab bar в `bottomNavigationBar` оставалась пустая полоса высотой с tab bar. Исправлено через `resizeToAvoidBottomInset: false` на обоих `Scaffold` и добавление `MediaQuery.viewInsetsOf(context).bottom` в `padding` у `ListView`.
3. **Лишний нижний отступ на вкладке пород (`af9dd18`).**
   `SafeArea` внутри `BreedsScreen` добавлял нижний системный отступ поверх уже выделенного места под tab bar. Исправлено через `SafeArea(bottom: false)` и `MediaQuery.removePadding(removeBottom: true)` в `HomeScreen`.
4. **Перехват долгого нажатия на кнопках лайк/пропуск виджетом `Tooltip` (`16fb34d`).**
   При удержании пальца всплывала стандартная системная подсказка и отменяла жест кнопки. `Tooltip` заменён на `Semantics(button: true, ...)`.
5. **Серый фон за карточками во время свайпа (`16fb34d`).**
   Из-за `scale: 0.96` у `CardSwiper` и подложки `#111114` при перетаскивании карточки снизу просвечивала серая полоса вместо чёрного фона tab bar. Исправлено на `Colors.black` и `scale: 1.0`.
6. **Излишнее усложнение блокировки кнопок через `Timer` (`18f2a4e`).**
   В первой версии `SwipeScreen` для защиты от дабл-тапов использовались `Timer` и флаг `_isButtonSwipeLocked`. При ревью упрощено до проверки интервала `300 мс` по `DateTime` в связке с индексной проверкой `index == _currentIndex` в `SwipeController`.
7. **Замечания анализатора по `DioExceptionType` и пустым `catch` (`18f2a4e`).**
   В `Dio 5.11.1` не был обработан кейс `DioExceptionType.transformTimeout`, а пустые блоки `on FormatException {}` давали `empty_catches`. Добавлен недостающий кейс и явный `continue` / `return`.
8. **Несоответствия чеклисту ТЗ перед сборкой (`7d010fc`).**
   Добавлены все 7 меток `Semantics(identifier: ...)` + `Key(...)`, создан `config.example.json`, удалена неиспользуемая зависимость `cupertino_icons`, уменьшен `_batchSize` с 10 до 3 (чтобы потеря сети в работе быстрее доходила до экрана ошибки), настроена собственная иконка и имя `CatTinder`.
