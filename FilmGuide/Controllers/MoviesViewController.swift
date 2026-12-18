//
//  MoviesViewController.swift
//  FilmGuide
//

import UIKit

/// Screen 1: movies from TMDB by category, with search, sorting and paging.
final class MoviesViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var categorySegmentedControl: UISegmentedControl!
    @IBOutlet private weak var sortSummaryLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var errorStackView: UIStackView!
    @IBOutlet private weak var errorLabel: UILabel!
    @IBOutlet private weak var emptyLabel: UILabel!
    @IBOutlet private weak var sortBarButton: UIBarButtonItem!

    // MARK: - Properties

    private let movieService: MovieServicing = MovieServiceFactory.makeService()
    private lazy var feed = MovieFeed(service: movieService)
    private let favoritesStore = FavoritesStore.shared
    private let genreCatalog = GenreCatalog.shared
    private let refreshControl = UIRefreshControl()
    /// Delays the search while the user is still typing.
    private var pendingSearch: DispatchWorkItem?

    /// What the table shows: the loaded movies after filter and sort.
    private var displayedMovies: [Movie] = []

    private var sortSettings = SortSettings.standard {
        didSet { applySort() }
    }

    private var state: ViewState = .loading {
        didSet { render(state) }
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        configureTableView()
        configureCategories()
        searchBar.delegate = self
        updateSortControls()
        updateFavoritesBadge()
        loadGenres()
        reloadMovies(from: .category(.popular))
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Favorites may have changed on another screen.
        tableView.reloadData()
    }

    // MARK: - Setup

    private func configureTableView() {
        tableView.registerMovieCell()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.keyboardDismissMode = .onDrag
        refreshControl.addTarget(self, action: #selector(pullToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    private func configureCategories() {
        categorySegmentedControl.removeAllSegments()
        for category in MovieCategory.allCases {
            categorySegmentedControl.insertSegment(withTitle: category.displayName, at: category.rawValue, animated: false)
        }
        categorySegmentedControl.selectedSegmentIndex = MovieCategory.popular.rawValue
    }

    // MARK: - Loading

    private func loadGenres() {
        movieService.fetchGenres { [weak self] result in
            // Genres are extra: without them the list still works ("Жанр не указан").
            guard case .success(let genres) = result else { return }
            self?.genreCatalog.update(with: genres)
            self?.tableView.reloadData()
        }
    }

    private func reloadMovies(from source: MovieListSource, showsSpinner: Bool = true) {
        if showsSpinner {
            state = .loading
        }
        feed.reload(source: source) { [weak self] result in
            self?.handlePageResult(result, isFirstPage: true)
        }
    }

    private func loadNextPage() {
        feed.loadNextPage { [weak self] result in
            self?.handlePageResult(result, isFirstPage: false)
        }
    }

    private func handlePageResult(_ result: Result<Void, NetworkError>, isFirstPage: Bool) {
        refreshControl.endRefreshing()
        switch result {
        case .success:
            applySort()
        case .failure(let error):
            if isFirstPage {
                state = .error(message: error.userMessage)
            } else {
                showAlert(title: "Не удалось загрузить ещё", message: error.userMessage)
            }
        }
    }

    @objc private func pullToRefresh() {
        reloadMovies(from: feed.source, showsSpinner: false)
    }

    // MARK: - Sort

    private func applySort() {
        displayedMovies = sortSettings.apply(to: feed.movies)
        updateSortControls()
        tableView.reloadData()
        state = displayedMovies.isEmpty ? .empty : .loaded
    }

    private func updateSortControls() {
        sortSummaryLabel.text = "Сортировка: \(sortSettings.summary)"
        let iconName = sortSettings.isStandard
            ? "line.3.horizontal.decrease.circle"
            : "line.3.horizontal.decrease.circle.fill"
        sortBarButton.image = UIImage(systemName: iconName)
    }

    // MARK: - State rendering

    private func render(_ state: ViewState) {
        switch state {
        case .loading:
            activityIndicator.startAnimating()
            setVisible(table: false, error: false, empty: false)
        case .loaded:
            activityIndicator.stopAnimating()
            setVisible(table: true, error: false, empty: false)
        case .empty:
            activityIndicator.stopAnimating()
            emptyLabel.text = feed.movies.isEmpty
                ? "Ничего не найдено."
                : "Нет фильмов под этот фильтр.\nИзмените настройки сортировки."
            setVisible(table: true, error: false, empty: true)
        case .error(let message):
            activityIndicator.stopAnimating()
            errorLabel.text = message
            setVisible(table: false, error: true, empty: false)
        }
    }

    private func setVisible(table: Bool, error: Bool, empty: Bool) {
        tableView.isHidden = !table
        errorStackView.isHidden = !error
        emptyLabel.isHidden = !empty
    }

    // MARK: - Actions

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadGenres()
        reloadMovies(from: feed.source)
    }

    @IBAction private func categoryChanged(_ sender: UISegmentedControl) {
        let category = MovieCategory(rawValue: sender.selectedSegmentIndex) ?? .popular
        pendingSearch?.cancel()
        searchBar.text = nil
        searchBar.resignFirstResponder()
        reloadMovies(from: .category(category))
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        super.prepare(for: segue, sender: sender)

        if segue.identifier == SegueIdentifier.showSort,
           let navigationController = segue.destination as? UINavigationController,
           let sortController = navigationController.topViewController as? SortViewController {
            // Data passed forward: the current settings.
            sortController.initialSettings = sortSettings
            // Data passed back: through the delegate below.
            sortController.delegate = self
            return
        }
        prepareDetail(for: segue, sender: sender)
    }
}

// MARK: - UITableViewDataSource

extension MoviesViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        displayedMovies.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueMovieCell(for: indexPath)
        let movie = displayedMovies[indexPath.row]
        cell.configure(with: movie, isFavorite: favoritesStore.isFavorite(movie))
        return cell
    }
}

// MARK: - UITableViewDelegate

extension MoviesViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        openDetail(for: displayedMovies[indexPath.row])
    }

    /// Paging: when one of the last 5 rows appears, load the next page.
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if indexPath.row >= displayedMovies.count - 5, feed.canLoadMore {
            loadNextPage()
        }
    }
}

// MARK: - UISearchBarDelegate

extension MoviesViewController: UISearchBarDelegate {

    /// Searches 0.5 s after the last typed letter; clearing the text
    /// returns to the selected category.
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        pendingSearch?.cancel()
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !query.isEmpty else {
            let category = MovieCategory(rawValue: categorySegmentedControl.selectedSegmentIndex) ?? .popular
            reloadMovies(from: .category(category))
            return
        }
        let search = DispatchWorkItem { [weak self] in
            self?.reloadMovies(from: .search(query: query))
        }
        pendingSearch = search
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: search)
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// MARK: - SortViewControllerDelegate

extension MoviesViewController: SortViewControllerDelegate {

    func sortViewController(_ controller: SortViewController, didApply settings: SortSettings) {
        sortSettings = settings
        controller.dismiss(animated: true)
    }

    func sortViewControllerDidCancel(_ controller: SortViewController) {
        controller.dismiss(animated: true)
    }
}

// MARK: - MovieDetailOpening

extension MoviesViewController: MovieDetailOpening {

    func movieDetailDidChangeFavorite(_ movie: Movie) {
        // The list is off screen now; its rows are reloaded in viewWillAppear.
        updateFavoritesBadge()
    }
}
