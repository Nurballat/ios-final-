//
//  UITableView+MovieCell.swift
//  FilmGuide
//

import UIKit

/// The movie list and the favorites list use the same cell from MovieCell.xib.
/// Registering and dequeuing it lives here, so it is written once.
extension UITableView {

    func registerMovieCell() {
        register(MovieCell.nib, forCellReuseIdentifier: MovieCell.reuseIdentifier)
    }

    func dequeueMovieCell(for indexPath: IndexPath) -> MovieCell {
        // Force cast is safe: the identifier is registered with MovieCell only.
        dequeueReusableCell(withIdentifier: MovieCell.reuseIdentifier, for: indexPath) as! MovieCell
    }
}
