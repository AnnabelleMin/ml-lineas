import Foundation

enum StyleOption: String, CaseIterable, Identifiable {
    case dreamy
    case noir
    case vivid
    case warm
    case cool

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dreamy:
            return "Dreamy"
        case .noir:
            return "Noir"
        case .vivid:
            return "Vivid"
        case .warm:
            return "Warm"
        case .cool:
            return "Cool"
        }
    }

    var filterName: String {
        switch self {
        case .dreamy:
            return "CIPhotoEffectProcess"
        case .noir:
            return "CIPhotoEffectNoir"
        case .vivid:
            return "CIPhotoEffectChrome"
        case .warm:
            return "CIPhotoEffectTransfer"
        case .cool:
            return "CIPhotoEffectTonal"
        }
    }
}
