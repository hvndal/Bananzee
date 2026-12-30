import CoreGraphics
import Foundation

struct PencilStroke: Identifiable {
    let id = UUID()
    let points: [CGPoint]
    let seed: Int
}

struct StickFigure {
    let origin: CGPoint
    let scale: Double
    let seed: Int
    let hasHair: Bool
}

enum StampKind: String, CaseIterable, Hashable {
    case mary = "mary"
    case wiseMan = "wise_man"
    case cat = "cat"
    case mouse = "mouse"
    case flower = "flower"
    case crown = "crown"

    var title: String {
        switch self {
        case .mary:
            return "Mary"
        case .wiseMan:
            return "Wise man"
        case .cat:
            return "Cat"
        case .mouse:
            return "Mouse"
        case .flower:
            return "Flower"
        case .crown:
            return "Crown"
        }
    }

    var imageName: String {
        "stamp_\(rawValue)"
    }

    var relativeSize: Double {
        switch self {
        case .mary, .wiseMan:
            return 0.24
        case .cat:
            return 0.18
        case .mouse:
            return 0.14
        case .flower, .crown:
            return 0.12
        }
    }
}

struct PlacedStamp: Identifiable {
    let id = UUID()
    let kind: StampKind
    let center: CGPoint
}
