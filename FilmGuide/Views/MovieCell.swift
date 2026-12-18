//
//  MovieCell.swift
//  FilmGuide
//

import UIKit

/// Custom table cell, laid out in MovieCell.xib.
final class MovieCell: UITableViewCell {

    // MARK: - Reuse

    static let reuseIdentifier = "MovieCell"
    static var nib: UINib { UINib(nibName: "MovieCell", bundle: nil) }

    // MARK: - Outlets

    @IBOutlet private weak var posterImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var genresLabel: UILabel!
    @IBOutlet private weak var originalTitleLabel: UILabel!
    @IBOutlet private weak var scoreLabel: UILabel!
    @IBOutlet private weak var favoriteImageView: UIImageView!

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        posterImageView.layer.cornerRadius = 6
    }

    /// A reused cell may still be loading the poster of the previous movie.
    /// Cancelling it here prevents a wrong image after fast scrolling.
    override func prepareForReuse() {
        super.prepareForReuse()
        posterImageView.cancelPosterLoading()
    }

    // MARK: - Configuration

    func configure(with movie: Movie, isFavorite: Bool) {
        titleLabel.text = movie.title
        genresLabel.text = GenreCatalog.shared.text(for: movie.genreIDs)
        subtitleLabel.text = movie.yearText
        originalTitleLabel.text = movie.originalTitleIfDifferent
        originalTitleLabel.isHidden = movie.originalTitleIfDifferent == nil
        scoreLabel.text = movie.ratingWithVotesText
        scoreLabel.textColor = UIColor.ratingColor(for: movie.voteAverage)
        favoriteImageView.isHidden = !isFavorite
        posterImageView.setPoster(from: movie.posterURL)
    }
}
