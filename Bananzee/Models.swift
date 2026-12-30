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
