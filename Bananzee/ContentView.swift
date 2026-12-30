import SwiftUI

struct ContentView: View {
    private let pencil = Color(red: 0.24, green: 0.25, blue: 0.28)

    var body: some View {
        VStack(spacing: 14) {
            header
            PencilPaperCanvas()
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
            Text("pencil & paper - checkpoint 1")
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(pencil.opacity(0.65))
        }
    }

    private var footer: some View {
        Text("Drag on the page to draw. The figures are here to test the pencil look.")
            .font(.system(size: 14, design: .rounded))
            .foregroundStyle(pencil.opacity(0.65))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .previewDevice(PreviewDevice(rawValue: "iPhone 14"))
    }
}
