//
//  ViewState.swift
//  FilmGuide
//

import Foundation

/// What the movie list is showing right now.
enum ViewState: Equatable {
    case loading
    case loaded
    case empty
    case error(message: String)
}
