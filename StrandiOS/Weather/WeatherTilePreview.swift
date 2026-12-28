#if os(iOS)
import SwiftUI

/// Miniature Mexico City sky tile used on the Super App launcher.
struct WeatherTilePreview: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [
                    Color(red: 0.29, green: 0.62, blue: 0.90),
                    Color(red: 0.98, green: 0.78, blue: 0.55)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            diorama
                .padding(.bottom, 6)
        }
        .frame(height: 88)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
        .accessibilityHidden(true)
    }

    private var diorama: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color(red: 0.42, green: 0.30, blue: 0.20))
                .frame(width: 78, height: 18)
                .offset(y: 16)

            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Color(red: 0.45, green: 0.60, blue: 0.36))
                .frame(width: 74, height: 28)
                .offset(y: 6)

            HStack(spacing: 4) {
                building(Color(red: 0.78, green: 0.40, blue: 0.28), height: 22)
                building(Color(red: 0.86, green: 0.64, blue: 0.32), height: 16)
                angel
                building(Color(red: 0.93, green: 0.86, blue: 0.72), height: 24)
                building(Color(red: 0.82, green: 0.50, blue: 0.46), height: 18)
            }
            .offset(y: -2)

            HStack(spacing: 18) {
                jacaranda
                Spacer()
                jacaranda
            }
            .frame(width: 70)
            .offset(y: 8)
        }
        .frame(width: 86, height: 58)
    }

    private func building(_ color: Color, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 1.5, style: .continuous)
            .fill(color)
            .frame(width: 12, height: height)
    }

    private var angel: some View {
        VStack(spacing: 0) {
            Circle()
                .fill(Color(red: 0.93, green: 0.74, blue: 0.28))
                .frame(width: 6, height: 6)
            Capsule()
                .fill(Color(red: 0.93, green: 0.90, blue: 0.82))
                .frame(width: 4, height: 22)
            Capsule()
                .fill(Color(red: 0.86, green: 0.82, blue: 0.72))
                .frame(width: 10, height: 4)
        }
    }

    private var jacaranda: some View {
        VStack(spacing: 0) {
            Circle()
                .fill(Color(red: 0.66, green: 0.40, blue: 0.82))
                .frame(width: 10, height: 10)
            Rectangle()
                .fill(Color(red: 0.38, green: 0.26, blue: 0.16))
                .frame(width: 2, height: 6)
        }
    }
}
#endif
