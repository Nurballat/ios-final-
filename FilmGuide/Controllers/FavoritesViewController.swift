//
//  FavoritesViewController.swift
//  FilmGuide
//

import UIKit

/// Second tab: movies the user saved. Swipe a row to remove it.
final class FavoritesViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyStackView: UIStackView!

    // MARK: - Properties

    private let favoritesStore = FavoritesStore.shared

    private var movies: [Movie] { favoritesStore.movies }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.registerMovieCell()
        tableView.dataSource = self
        tableView.delegate = self
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadFavorites()
    }

    // MARK: - UI

    private func reloadFavorites() {
        tableView.reloadData()
        emptyStackView.isHidden = !movies.isEmpty
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        super.prepare(for: segue, sender: sender)
        prepareDetail(for: segue, sender: sender)
    }
}

// MARK: - UITableViewDataSource

extension FavoritesViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        movies.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueMovieCell(for: indexPath)
        cell.configure(with: movies[indexPath.row], isFavorite: true)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension FavoritesViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        openDetail(for: movies[indexPath.row])
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        let movie = movies[indexPath.row]
        let removeAction = UIContextualAction(style: .destructive, title: "Удалить") { [weak self] _, _, completion in
            guard let self = self else {
                completion(false)
                return
            }
            self.favoritesStore.remove(movie)
            tableView.deleteRows(at: [indexPath], with: .automatic)
            self.emptyStackView.isHidden = !self.movies.isEmpty
            self.updateFavoritesBadge()
            completion(true)
        }
        removeAction.image = UIImage(systemName: "heart.slash")
        return UISwipeActionsConfiguration(actions: [removeAction])
    }
}

// MARK: - MovieDetailOpening

extension FavoritesViewController: MovieDetailOpening {

    func movieDetailDidChangeFavorite(_ movie: Movie) {
        // The movie may have been removed on the detail screen;
        // the list itself is reloaded in viewWillAppear.
        updateFavoritesBadge()
    }
}
