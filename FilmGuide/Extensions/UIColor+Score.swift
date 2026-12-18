//
//  UIColor+Score.swift
//  FilmGuide
//

import UIKit

extension UIColor {

    /// Green for good ratings, orange for average, red for low (TMDB scale 0...10).
    /// Used by the cell and the detail screen.
    static func ratingColor(for rating: Double) -> UIColor {
        switch rating {
        case 7.5...:
            return .systemGreen
        case 6..<7.5:
            return .systemOrange
        default:
            return .systemRed
        }
    }
}
