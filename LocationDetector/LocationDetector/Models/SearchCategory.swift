import Foundation

enum SearchCategory: String, CaseIterable {
    case cafes = "Cafes"
    case restaurants = "Restaurants"
    case hospitals = "Hospitals"
    case petrolPumps = "Petrol Pumps"

    var query: String {
        switch self {
        case .cafes:
            return "Cafe"
        case .restaurants:
            return "Restaurant"
        case .hospitals:
            return "Hospital"
        case .petrolPumps:
            return "Petrol Pump"
        }
    }
}

