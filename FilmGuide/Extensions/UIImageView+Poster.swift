//
//  UIImageView+Poster.swift
//  FilmGuide
//

import Kingfisher
import UIKit

/// One place for image loading, so the cell and the detail screen
/// load posters the same way (Kingfisher: download + memory/disk cache).
extension UIImageView {

    func setPoster(from url: URL?) {
        let placeholder = UIImage(systemName: "film")
        kf.indicatorType = .activity
        kf.setImage(
            with: url,
            placeholder: placeholder,
            options: [.transition(.fade(0.25)), .cacheOriginalImage]
        )
    }

    /// Stops a download that is still running, for a reused cell.
    func cancelPosterLoading() {
        kf.cancelDownloadTask()
        image = nil
    }
}
