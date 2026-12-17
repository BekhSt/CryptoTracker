
import Foundation

struct Coin: Identifiable, Codable {

    let id: String
    let symbol: String
    let name: String
    let image: String?
    let current_price: Double?
    let total_volume: Double?
    let price_change_percentage_24h: Double?
    let market_cap_rank: Int?

}

