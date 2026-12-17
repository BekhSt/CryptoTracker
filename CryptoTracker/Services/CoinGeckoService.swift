import Foundation

final class CoinGeckoService {

    private let baseURL = "https://api.coingecko.com/api/v3"

    private var apiKey: String {
        guard
            let url = Bundle.main.url(
                forResource: "Secrets",
                withExtension: "plist"
            ),
            let data = try? Data(contentsOf: url),
            let plist = try? PropertyListSerialization.propertyList(
                from: data,
                options: [],
                format: nil
            ) as? [String: String],
            let key = plist["COINGECKO_API_KEY"]
        else {
            fatalError("CoinGecko API key not found")
        }

        return key
    }

    func fetchCoins() async throws -> [Coin] {

        guard var components = URLComponents(
            string: "\(baseURL)/coins/markets"
        ) else {
            throw URLError(.badURL)
        }

        components.queryItems = [
            URLQueryItem(name: "vs_currency", value: "usd"),
            URLQueryItem(name: "order", value: "market_cap_desc"),
            URLQueryItem(name: "per_page", value: "20"),
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "sparkline", value: "false"),
            URLQueryItem(
                name: "price_change_percentage",
                value: "24h"
            )
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        var request = URLRequest(
            url: url,
            cachePolicy: .reloadIgnoringLocalCacheData,
            timeoutInterval: 30
        )

        request.setValue(
            apiKey,
            forHTTPHeaderField: "x-cg-demo-api-key"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        print("CoinGecko HTTP Status: \(httpResponse.statusCode)")

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NSError(
                domain: "CoinGecko",
                code: httpResponse.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "API error: HTTP \(httpResponse.statusCode)"
                ]
            )
        }

        let coins = try JSONDecoder().decode(
            [Coin].self,
            from: data
        )

        return coins
    }
    
    // MARK: - Fetch Favorite Coins

    func fetchFavoriteCoins(ids: [String]) async throws -> [Coin] {

        guard !ids.isEmpty else {
            return []
        }

        guard var components = URLComponents(
            string: "\(baseURL)/coins/markets"
        ) else {
            throw URLError(.badURL)
        }

        components.queryItems = [
            URLQueryItem(name: "vs_currency", value: "usd"),
            URLQueryItem(name: "ids", value: ids.joined(separator: ",")),
            URLQueryItem(name: "order", value: "market_cap_desc"),
            URLQueryItem(name: "per_page", value: "250"),
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "sparkline", value: "false"),
            URLQueryItem(name: "price_change_percentage", value: "24h")
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        var request = URLRequest(
            url: url,
            cachePolicy: .reloadIgnoringLocalCacheData,
            timeoutInterval: 30
        )

        request.setValue(
            apiKey,
            forHTTPHeaderField: "x-cg-demo-api-key"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        print("CoinGecko HTTP Status: \(httpResponse.statusCode)")

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NSError(
                domain: "CoinGecko",
                code: httpResponse.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "API error: HTTP \(httpResponse.statusCode)"
                ]
            )
        }

        return try JSONDecoder().decode([Coin].self, from: data)
    }

    // MARK: - Fetch Price History

    func fetchPriceHistory(
        coinID: String,
        days: String
    ) async throws -> [PricePoint] {

        guard var components = URLComponents(
            string: "\(baseURL)/coins/\(coinID)/market_chart"
        ) else {
            throw URLError(.badURL)
        }

        components.queryItems = [
            URLQueryItem(name: "vs_currency", value: "usd"),
            URLQueryItem(name: "days", value: days)
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)

        request.setValue(
            apiKey,
            forHTTPHeaderField: "x-cg-demo-api-key"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let result = try JSONDecoder().decode(
            MarketChartResponse.self,
            from: data
        )

        let points = result.prices.compactMap { item -> PricePoint? in

            guard item.count >= 2 else {
                return nil
            }

            let date = Date(
                timeIntervalSince1970: item[0] / 1000
            )

            let price = item[1]

            return PricePoint(
                date: date,
                price: price
            )
        }

        return points
    }
    
    
    // MARK: - Market Chart Response

    private struct MarketChartResponse: Decodable {

        let prices: [[Double]]
    }


}

