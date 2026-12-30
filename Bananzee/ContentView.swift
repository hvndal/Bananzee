import SwiftUI

struct ContentView: View {
    @State private var selectedStamp: StampKind? = nil
    @State private var placedStamps: [PlacedStamp] = []

    private let pencil = Color(red: 0.24, green: 0.25, blue: 0.28)

    var body: some View {
        VStack(spacing: 12) {
            header
            stampToolbar
            PencilPaperCanvas(selectedStamp: $selectedStamp, placedStamps: $placedStamps)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color(red: 0.55, green: 0.50, blue: 0.42, opacity: 0.35), lineWidth: 1)
                )
                .padding(.horizontal, 16)
            footer
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 20)
        .background(Color(red: 0.91, green: 0.89, blue: 0.84))
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text("MY PICTURE BOOK")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(pencil)
                .rotationEffect(.degrees(-1))
            Text("pencil & paper - checkpoint 2")
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(pencil.opacity(0.65))
        }
    }

    private var stampToolbar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Button(action: { selectedStamp = nil }) {
                    Label("Pencil", systemImage: "pencil")
                        .font(.system(size: 13, design: .rounded))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(
                            selectedStamp == nil ? pencil : Color.white,
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                        .foregroundStyle(selectedStamp == nil ? Color.white : pencil)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(pencil, lineWidth: 1.5)
                        )
                }

                ForEach(StampKind.allCases, id: \.self) { stamp in
                    Button(action: {
                        selectedStamp = selectedStamp == stamp ? nil : stamp
                    }) {
                        VStack(spacing: 2) {
                            Image(stamp.imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 28, height: 28)
                            Text(stamp.title)
                                .font(.system(size: 10, design: .rounded))
                        }
                        .frame(minWidth: 52)
                        .padding(6)
                        .foregroundStyle(pencil)
                        .background(
                            Color.white.opacity(0.75),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(selectedStamp == stamp ? pencil : Color.clear, lineWidth: 2)
                        )
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var footer: some View {
        Text(footerText)
            .font(.system(size: 14, design: .rounded))
            .foregroundStyle(pencil.opacity(0.65))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
    }

    private var footerText: String {
        guard let stamp = selectedStamp else {
            return "Drag on the page to draw. Choose a stamp to place it."
        }
        return "Tap the page to place \(stamp.title). Tap the stamp again for the pencil."
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .previewDevice(PreviewDevice(rawValue: "iPhone 14"))
    }
}
