# FilmGuide

**Гид по фильмам: популярные фильмы, классика, новинки в кино, поиск, подробная карточка, сортировка с фильтрами и избранное.**

Финальный проект по iOS-разработке. Swift + UIKit, вёрстка только в Storyboard / XIB (Auto Layout + UIStackView).

**Команда:** _Имя Фамилия_ (индивидуальный проект)

---

## API

**TMDB (The Movie Database) API v3**: публичный API, нужен бесплатный ключ.

- Документация: <https://developer.themoviedb.org/docs>
- Используемые запросы (язык ответов `ru-RU`, по 20 фильмов на страницу):

| Запрос | Зачем |
|---|---|
| `GET /movie/popular`, `/movie/now_playing`, `/movie/upcoming` | Категории «Популярные», «В кино», «Скоро» |
| `GET /discover/movie?sort_by=vote_average.desc&vote_count.gte=5000&primary_release_date.lte=2005-12-31` | Категория «Классика» |
| `GET /search/movie?query=…` | Поиск (запускается через 0,5 с после ввода) |
| `GET /movie/{id}?append_to_response=credits` | Длительность, слоган, жанры и режиссёр на экране деталей |
| `GET /genre/movie/list` | Названия жанров по их id |
| `https://image.tmdb.org/t/p/w342/…` | Постеры и фоновые кадры |

Поля в JSON названы в snake_case (`original_title`, `vote_average`, `genre_ids`, `total_pages`), поэтому в моделях используются `CodingKeys`.

### API-ключ (в репозитории его нет)

1. Зарегистрируйтесь на themoviedb.org и получите ключ: *Settings → API* (нужен «API Key», v3 auth).
2. Скопируйте `Config/Secrets.example.xcconfig` в `Config/Secrets.xcconfig`.
3. Вставьте ключ: `TMDB_API_KEY = ваш_ключ` (без кавычек).

Как ключ попадает в приложение: `Secrets.xcconfig` → настройка сборки `TMDB_API_KEY` → ключ `TMDBAPIKey` в `Info.plist` → `TMDBConfiguration.apiKey`.
`Config/Secrets.xcconfig` добавлен в `.gitignore`. Без ключа приложение собирается и показывает понятную ошибку.

## Экраны

| # | Экран | Что делает |
|---|-------|------------|
| 1 | **Фильмы** (`MoviesViewController`) | `UITableView` с кастомной ячейкой (постер, название, жанры, год, оригинальное название, рейтинг). Категории (`UISegmentedControl`), поиск (`UISearchBar`), подгрузка страниц при прокрутке, pull-to-refresh. Состояния «загрузка», «ошибка + Повторить», «ничего не найдено». |
| 2 | **Детали** (`MovieDetailViewController`) | Push по нажатию на строку. Сразу показывает данные из списка, затем догружает длительность, режиссёра и слоган (свой индикатор загрузки). Кнопки «В избранное» и «Поделиться». |
| 3 | **Сортировка** (`SortViewController`) | Модальный экран. Поле сортировки (`UISegmentedControl`), направление (`UISwitch`), минимальный рейтинг (`UISlider`, 0–10), жанр (кнопка с меню `UIMenu`). Результат возвращается в список через **собственный delegate-протокол**. |
| 4 | **Избранное** (`FavoritesViewController`) | Вторая вкладка `UITabBarController`. Сохранённые фильмы (UserDefaults), удаление свайпом, счётчик на вкладке. |

## Скриншоты

> Положите скриншоты в папку `Screenshots/` с такими именами.

| Список | Загрузка | Ошибка | Детали | Сортировка | Избранное |
|---|---|---|---|---|---|
| ![](Screenshots/list.png) | ![](Screenshots/loading.png) | ![](Screenshots/error.png) | ![](Screenshots/detail.png) | ![](Screenshots/sort.png) | ![](Screenshots/favorites.png) |

**Как показать загрузку и ошибку.** В Xcode: *Product → Scheme → Edit Scheme… → Run → Arguments*, включите:

- `-slowLoading`: спиннер крутится 60 секунд (`MockMovieService`);
- `-mockError`: экран ошибки «Нет подключения к интернету» с кнопкой «Повторить».

Скриншот в симуляторе: `⌘S`.

## Swift-пакеты (SPM)

| Пакет | Версия | Зачем |
|---|---|---|
| [Kingfisher](https://github.com/onevcat/Kingfisher) | 8.x | Загрузка постеров с кэшем в памяти и на диске. Умеет отменять загрузку (`kf.cancelDownloadTask()`), поэтому при переиспользовании ячейки не появляется чужая картинка. Плавное появление и индикатор загрузки работают без лишнего кода. |

`Package.resolved` лежит в `FilmGuide.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/` и закоммичен.

## Как запустить

1. Получите ключ TMDB и создайте `Config/Secrets.xcconfig` (см. выше).
2. Откройте `FilmGuide.xcodeproj` в Xcode 16 или новее. Kingfisher скачается сам.
3. Выберите симулятор iPhone и нажмите **Run** (`⌘R`).

Минимальная версия: iOS 16, только iPhone, портретная ориентация.

## Структура проекта

```
Config/             App.xcconfig, Secrets.example.xcconfig (Secrets.xcconfig не в git)
FilmGuide/
├── App/            AppDelegate, SceneDelegate
├── Models/         Movie, MovieDetails, Genre, MovieCategory + MoviePage, SortSettings + SortField, ViewState
├── Networking/     APIClient, TMDBConfiguration, MovieService (протокол + 2 реализации), MovieFeed (страницы), NetworkError
├── Storage/        FavoritesStore (UserDefaults), GenreCatalog (жанры по id)
├── Controllers/    4 view controller'а + протокол MovieDetailOpening
├── Views/          MovieCell.swift + MovieCell.xib (кастомная ячейка)
├── Extensions/     UIImageView+Poster, UITableView+MovieCell, UIColor+Score, UIViewController+Alert
└── Resources/      Main.storyboard, LaunchScreen.storyboard, Assets (AppIcon, цвета)
```

## Соответствие требованиям

| Требование | Где в проекте |
|---|---|
| Список из API (`UITableView`) | `MoviesViewController`, `TMDBMovieService`, `MovieFeed` |
| Детальный экран по нажатию, push | segue `showDetail` в `Main.storyboard`, `MovieDetailOpening.openDetail` |
| Третий экран возвращает данные | `SortViewController` → `SortViewControllerDelegate` |
| Данные вперёд | `prepare(for:sender:)`: `movie` в детали, `initialSettings` в сортировку |
| Данные назад: delegate **и** closure | `SortViewControllerDelegate`; closure `onFavoriteChanged` в деталях |
| Модальный экран | Сортировка (segue `presentation`), `UIActivityViewController`, `UIAlertController` |
| `UINavigationController` + `UITabBarController` | `Main.storyboard`: 2 вкладки, в каждой свой navigation controller |
| `URLSession` + `Codable` + `CodingKeys` | `APIClient.get(_:as:completion:)`, `Movie.CodingKeys`, `MoviePage.CodingKeys` |
| UI обновляется на main thread | `DispatchQueue.main.async` в `APIClient` |
| Состояния загрузки и ошибки | `ViewState` + `render(_:)` в `MoviesViewController`; индикатор на экране деталей |
| Сеть отделена от VC | Папка `Networking/`, VC видит только протокол `MovieServicing` |
| Нет API-ключей в коде | Ключ в `Config/Secrets.xcconfig` (в `.gitignore`), читается из `Info.plist` |
| Кастомная ячейка, корректный reuse | `MovieCell.xib`, `prepareForReuse()` отменяет загрузку картинки |
| ≥ 5 стандартных компонентов | UILabel, UIButton, UIImageView, UISearchBar, UISwitch, UISegmentedControl, UISlider, UIActivityIndicatorView, UIScrollView, UIStackView |
| Outlets `private` | Все `@IBOutlet private weak var` |
| Auto Layout только в Storyboard | В коде нет ни одного `NSLayoutConstraint` или anchor |
| Длинный текст не ломает вёрстку | Многострочные метки `numberOfLines = 0`, детали в `UIScrollView` |
| SPM | Kingfisher |
| Иконка и Launch Screen | `Assets.xcassets/AppIcon`, `LaunchScreen.storyboard` |
| Модели — struct | `Movie`, `MovieDetails`, `Genre`, `MoviePage`, `SortSettings`, `APIClient`, сервисы |
| enum | `MovieCategory`, `MovieListSource`, `SortField`, `ViewState`, `NetworkError`, `TMDBConfiguration` |
| Словарь (`Dictionary`) для данных | `GenreCatalog.namesByID: [Int: Genre]` |
| Протокол с 2+ реализациями | `MovieServicing`: `TMDBMovieService`, `MockMovieService`; `MovieDetailOpening`: 2 VC |
| Расширения для conformances | `extension MoviesViewController: UITableViewDataSource` и т. д. |
| Функция с closure | `APIClient.get(...completion:)`, `MovieServicing.fetchMovies(...completion:)` |
| Computed properties | `Movie.year`, `.ratingText`, `.posterURL`, `MovieDetails.director`, `SortSettings.summary` |
| Нет force unwrap | Только `IBOutlet` и `as! MovieCell` при dequeue |
| Нет дублирования | Ячейка в одном XIB; регистрация и dequeue в `UITableView+MovieCell`; переход на детали в расширении протокола `MovieDetailOpening`; цвет рейтинга в `UIColor.ratingColor`; один `request(_:parameters:)` для всех запросов TMDB |
| `.gitignore` | Исключены `xcuserdata`, `DerivedData`, `Config/Secrets.xcconfig` |
