import Foundation

struct PricePoint: Identifiable {

    let id = UUID()
    let date: Date
    let price: Double
}

enum ChartPeriod: String, CaseIterable, Identifiable {

    case day = "1D"
    case week = "7D"
    case month = "1M"
    case threeMonths = "3M"
    case year = "1Y"
    case all = "ALL"

    var id: String {
        rawValue
    }

    var days: String {
        switch self {
        case .day: return "1"
        case .week: return "7"
        case .month: return "30"
        case .threeMonths: return "90"
        case .year: return "365"
        case .all: return "max"
        }
    }
}


