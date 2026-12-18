//
//  APIClient.swift
//  FilmGuide
//

import Foundation

/// A thin generic wrapper around URLSession + JSONDecoder.
///
/// A struct: it keeps no changing state, it only holds a session and a decoder.
struct APIClient {

    // MARK: - Properties

    private let session: URLSession
    private let decoder: JSONDecoder

    // MARK: - Init

    init(session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.session = session
        self.decoder = decoder
    }

    // MARK: - Requests

    /// Loads `url` and decodes the JSON into `T`.
    /// The completion closure is always called on the main thread,
    /// so view controllers can update the UI right away.
    func get<T: Decodable>(
        _ url: URL,
        as type: T.Type,
        completion: @escaping (Result<T, NetworkError>) -> Void
    ) {
        let task = session.dataTask(with: url) { data, response, error in
            let result: Result<T, NetworkError> = Self.makeResult(
                data: data,
                response: response,
                error: error,
                decoder: decoder
            )
            DispatchQueue.main.async {
                completion(result)
            }
        }
        task.resume()
    }

    // MARK: - Private

    private static func makeResult<T: Decodable>(
        data: Data?,
        response: URLResponse?,
        error: Error?,
        decoder: JSONDecoder
    ) -> Result<T, NetworkError> {
        if let error = error {
            let isOffline = (error as? URLError)?.code == .notConnectedToInternet
            return .failure(isOffline ? .noConnection : .transport(error))
        }
        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            return .failure(.badStatus(code: httpResponse.statusCode))
        }
        guard let data = data else {
            return .failure(.noData)
        }
        do {
            return .success(try decoder.decode(T.self, from: data))
        } catch {
            return .failure(.decoding(error))
        }
    }
}
