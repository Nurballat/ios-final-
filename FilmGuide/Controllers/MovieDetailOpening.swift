//
//  MovieDetailOpening.swift
//  FilmGuide
//

import UIKit

/// Segue identifiers set in Main.storyboard.
enum SegueIdentifier {
    static let showDetail = "showDetail"
    static let showSort = "showSort"
}

/// A screen that lists movies and opens the detail screen.
/// Both the movie list and the favorites list adopt it,
/// so the "open detail" logic is written once, in the protocol extension.
protocol MovieDetailOpening: UIViewController {
    /// Called when the user adds or removes a favorite on the detail screen.
    func movieDetailDidChangeFavorite(_ movie: Movie)
}

extension MovieDetailOpening {

    func openDetail(for movie: Movie) {
        performSegue(withIdentifier: SegueIdentifier.showDetail, sender: movie)
    }

    /// Call from `prepare(for:sender:)`. Passes the movie forward and
    /// receives favorite changes back through a closure.
    func prepareDetail(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == SegueIdentifier.showDetail,
              let detailController = segue.destination as? MovieDetailViewController,
              let movie = sender as? Movie else { return }

        detailController.movie = movie
        detailController.onFavoriteChanged = { [weak self] changedMovie in
            self?.movieDetailDidChangeFavorite(changedMovie)
        }
    }

    /// Shows the number of favorites as a badge on the "Избранное" tab.
    func updateFavoritesBadge() {
        let count = FavoritesStore.shared.movies.count
        tabBarController?.viewControllers?.last?.tabBarItem.badgeValue = count > 0 ? "\(count)" : nil
    }
}
