import Foundation
import SwiftUI

struct PencilPaperCanvas: View {
    @Binding var selectedStamp: StampKind?
    @Binding var placedStamps: [PlacedStamp]

    @State private var strokes: [PencilStroke] = []
    @State private var currentPoints: [CGPoint] = []

    init(selectedStamp: Binding<StampKind?>, placedStamps: Binding<[PlacedStamp]>) {
        _selectedStamp = selectedStamp
        _placedStamps = placedStamps
        _strokes = State(wrappedValue: [])
        _currentPoints = State(wrappedValue: [])
    }

    private let figures = [
        StickFigure(origin: CGPoint(x: 0.22, y: 0.50), scale: 0.23, seed: 11, hasHair: true),
        StickFigure(origin: CGPoint(x: 0.55, y: 0.52), scale: 0.16, seed: 23, hasHair: false),
        StickFigure(origin: CGPoint(x: 0.72, y: 0.52), scale: 0.16, seed: 37, hasHair: false),
        StickFigure(origin: CGPoint(x: 0.89, y: 0.52), scale: 0.16, seed: 41, hasHair: false)
    ]

    private let paper = Color(red: 1, green: 0.992, blue: 0.965)
    private let pencil = Color(red: 0.24, green: 0.25, blue: 0.28, opacity: 0.88)
    private let grain = Color(red: 0.42, green: 0.39, blue: 0.32, opacity: 0.10)
    private let line = Color(red: 0.55, green: 0.72, blue: 0.88, opacity: 0.28)
    private let margin = Color(red: 0.90, green: 0.55, blue: 0.55, opacity: 0.38)

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                Canvas { context, size in
                    let rect = CGRect(origin: .zero, size: size)
                    context.fill(Path(rect), with: .color(paper))
                    context.fill(PaperGrainShape(seed: 7).path(in: rect), with: .color(grain))
                    context.stroke(NotebookLinesShape().path(in: rect), with: .color(line), lineWidth: 1)
                    context.stroke(MarginLineShape().path(in: rect), with: .color(margin), lineWidth: 1.2)

                    for figure in figures {
                        context.stroke(
                            StickFigureShape(figure: figure).path(in: rect),
                            with: .color(pencil),
                            lineWidth: 1.5
                        )
                    }

                    for stroke in strokes {
                        context.stroke(
                            PencilStrokeShape(stroke: stroke).path(in: rect),
                            with: .color(pencil),
                            lineWidth: 1.7
                        )
                    }

                    if !currentPoints.isEmpty {
                        let current = PencilStroke(points: currentPoints, seed: 999)
                        context.stroke(
                            PencilStrokeShape(stroke: current).path(in: rect),
                            with: .color(pencil),
                            lineWidth: 1.7
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                ForEach(placedStamps) { stamp in
                    Image(stamp.kind.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: min(geometry.size.width, geometry.size.height) * stamp.kind.relativeSize,
                            height: min(geometry.size.width, geometry.size.height) * stamp.kind.relativeSize
                        )
                        .position(
                            x: stamp.center.x * geometry.size.width,
                            y: stamp.center.y * geometry.size.height
                        )
                        .allowsHitTesting(false)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard selectedStamp == nil else { return }
                        guard geometry.size.width > 0, geometry.size.height > 0 else { return }
                        let location = CGPoint(
                            x: value.startLocation.x + value.translation.width,
                            y: value.startLocation.y + value.translation.height
                        )
                        let point = CGPoint(
                            x: location.x / geometry.size.width,
                            y: location.y / geometry.size.height
                        )
                        guard (0.0...1.0).contains(point.x), (0.0...1.0).contains(point.y) else { return }

                        if currentPoints.isEmpty {
                            currentPoints = [point]
                        } else if distance(currentPoints[currentPoints.count - 1], point) > 0.004 {
                            currentPoints.append(point)
                        }
                    }
                    .onEnded { value in
                        guard geometry.size.width > 0, geometry.size.height > 0 else { return }

                        if let stamp = selectedStamp {
                            let translation = value.translation
                            let dragDistance = sqrt(translation.width * translation.width + translation.height * translation.height)
                            guard dragDistance < 12 else { return }
                            let location = CGPoint(
                                x: value.startLocation.x + translation.width,
                                y: value.startLocation.y + translation.height
                            )
                            let point = CGPoint(
                                x: location.x / geometry.size.width,
                                y: location.y / geometry.size.height
                            )
                            guard (0.0...1.0).contains(point.x), (0.0...1.0).contains(point.y) else { return }
                            placedStamps.append(PlacedStamp(kind: stamp, center: point))
                            currentPoints = []
                            return
                        }

                        guard !currentPoints.isEmpty else { return }
                        strokes.append(PencilStroke(points: currentPoints, seed: Int.random(in: 0...100_000)))
                        currentPoints = []
                    }
            )
            .accessibilityLabel(accessibilityText)
        }
    }

    private var accessibilityText: String {
        guard let stamp = selectedStamp else {
            return "Pencil drawing paper. Drag to draw."
        }
        return "Stamp paper. Tap to place \(stamp.title)."
    }

    private func distance(_ first: CGPoint, _ second: CGPoint) -> Double {
        let dx = first.x - second.x
        let dy = first.y - second.y
        return sqrt(dx * dx + dy * dy)
    }
}
