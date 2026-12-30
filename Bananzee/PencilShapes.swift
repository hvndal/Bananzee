import Foundation
import SwiftUI

struct PencilStrokeShape: Shape {
    let stroke: PencilStroke

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard !stroke.points.isEmpty else { return path }

        if stroke.points.count == 1 {
            let point = mapNormalizedPoint(stroke.points[0], in: rect)
            path.addEllipse(in: CGRect(x: point.x - 2.4, y: point.y - 2.4, width: 4.8, height: 4.8))
            return path
        }

        let points = stroke.points.map { mapNormalizedPoint($0, in: rect) }
        appendRoughPath(&path, points: points, seed: stroke.seed)
        return path
    }
}

struct StickFigureShape: Shape {
    let figure: StickFigure

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let unit = min(rect.width, rect.height) * figure.scale

        func map(_ point: CGPoint) -> CGPoint {
            CGPoint(
                x: rect.minX + figure.origin.x * rect.width + point.x * unit,
                y: rect.minY + figure.origin.y * rect.height + point.y * unit
            )
        }

        func mapped(_ points: [CGPoint]) -> [CGPoint] {
            points.map { map($0) }
        }

        appendRoughPath(
            &path,
            points: mapped(ellipsePoints(center: CGPoint(x: 0, y: -0.65), radius: 0.22, count: 18)),
            seed: figure.seed,
            closed: true
        )
        appendRoughPath(
            &path,
            points: mapped([CGPoint(x: 0, y: -0.43), CGPoint(x: 0.02, y: 0.15)]),
            seed: figure.seed + 101
        )
        appendRoughPath(
            &path,
            points: mapped([
                CGPoint(x: -0.38, y: -0.22),
                CGPoint(x: -0.05, y: -0.32),
                CGPoint(x: 0.38, y: -0.20)
            ]),
            seed: figure.seed + 202
        )
        appendRoughPath(
            &path,
            points: mapped([CGPoint(x: 0.02, y: 0.15), CGPoint(x: -0.28, y: 0.65)]),
            seed: figure.seed + 303
        )
        appendRoughPath(
            &path,
            points: mapped([CGPoint(x: 0.02, y: 0.15), CGPoint(x: 0.30, y: 0.62)]),
            seed: figure.seed + 404
        )
        appendRoughPath(
            &path,
            points: mapped(ellipsePoints(center: CGPoint(x: -0.08, y: -0.68), radius: 0.025, count: 8)),
            seed: figure.seed + 505,
            closed: true
        )
        appendRoughPath(
            &path,
            points: mapped(ellipsePoints(center: CGPoint(x: 0.08, y: -0.68), radius: 0.025, count: 8)),
            seed: figure.seed + 606,
            closed: true
        )
        appendRoughPath(
            &path,
            points: mapped([
                CGPoint(x: -0.10, y: -0.55),
                CGPoint(x: 0, y: -0.48),
                CGPoint(x: 0.10, y: -0.55)
            ]),
            seed: figure.seed + 707
        )

        if figure.hasHair {
            appendRoughPath(
                &path,
                points: mapped([
                    CGPoint(x: -0.18, y: -0.82),
                    CGPoint(x: -0.28, y: -0.58),
                    CGPoint(x: -0.24, y: -0.36)
                ]),
                seed: figure.seed + 808
            )
            appendRoughPath(
                &path,
                points: mapped([
                    CGPoint(x: 0.18, y: -0.82),
                    CGPoint(x: 0.28, y: -0.58),
                    CGPoint(x: 0.24, y: -0.36)
                ]),
                seed: figure.seed + 909
            )
        }

        return path
    }
}

struct NotebookLinesShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        var y = rect.minY + 28

        while y < rect.maxY {
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
            y += 28
        }

        return path
    }
}

struct MarginLineShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let x = rect.minX + 44
        path.move(to: CGPoint(x: x, y: rect.minY))
        path.addLine(to: CGPoint(x: x, y: rect.maxY))
        return path
    }
}

struct PaperGrainShape: Shape {
    let seed: Int

    func path(in rect: CGRect) -> Path {
        var path = Path()

        for index in 0..<180 {
            let grainSeed = seed + index * 3
            let x = rect.minX + pencilNoise(grainSeed, salt: 1) * rect.width
            let y = rect.minY + pencilNoise(grainSeed, salt: 2) * rect.height
            let radius = 0.35 + pencilNoise(grainSeed, salt: 3) * 0.75
            path.addEllipse(in: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
        }

        return path
    }
}

func mapNormalizedPoint(_ point: CGPoint, in rect: CGRect) -> CGPoint {
    CGPoint(
        x: rect.minX + point.x * rect.width,
        y: rect.minY + point.y * rect.height
    )
}

func appendRoughPath(_ path: inout Path, points: [CGPoint], seed: Int, closed: Bool = false) {
    for pass in 0..<2 {
        let roughPoints = points.enumerated().map { index, point in
            let roughSeed = seed + pass * 101 + index * 17
            return CGPoint(
                x: point.x + pencilJitter(roughSeed, salt: 1, amount: 1.4),
                y: point.y + pencilJitter(roughSeed, salt: 2, amount: 1.4)
            )
        }
        appendPencilSubpath(&path, points: roughPoints, closed: closed)
    }
}

func appendPencilSubpath(_ path: inout Path, points: [CGPoint], closed: Bool) {
    guard let first = points.first else { return }
    path.move(to: first)

    for point in points.dropFirst() {
        path.addLine(to: point)
    }

    if closed {
        path.closeSubpath()
    }
}

func ellipsePoints(center: CGPoint, radius: Double, count: Int) -> [CGPoint] {
    (0..<count).map { index in
        let angle = Double(index) / Double(count) * 2 * Double.pi
        return CGPoint(
            x: center.x + cos(angle) * radius,
            y: center.y + sin(angle) * radius
        )
    }
}

func pencilNoise(_ seed: Int, salt: Int) -> Double {
    let value = sin(Double(seed) * 12.9898 + Double(salt) * 78.233) * 43758.5453
    return value - floor(value)
}

func pencilJitter(_ seed: Int, salt: Int, amount: Double) -> Double {
    (pencilNoise(seed, salt: salt) - 0.5) * amount
}
