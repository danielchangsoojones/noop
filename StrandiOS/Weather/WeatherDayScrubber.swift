#if os(iOS)
import SwiftUI

/// Curved 24-hour scrubber. Progress 0 is 6 AM; the thumb rides a sine wave and
/// swaps a warm sun for a white moon after dusk.
struct WeatherDayScrubber: View {
    @Binding var progress: Double
    let ink: Color
    let isNight: Bool
    var onScrubbing: (Bool) -> Void

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            let thumb = point(for: progress, width: width, height: height)

            ZStack {
                wavePath(width: width, height: height)
                    .stroke(ink.opacity(0.28), style: StrokeStyle(lineWidth: 3, lineCap: .round))

                wavePath(width: width, height: height)
                    .trim(from: 0, to: max(0.001, progress))
                    .stroke(ink.opacity(0.7), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))

                labels(width: width, height: height)

                thumbView
                    .position(thumb)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                onScrubbing(true)
                                progress = min(1, max(0, value.location.x / width))
                            }
                            .onEnded { _ in
                                onScrubbing(false)
                            }
                    )
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        onScrubbing(true)
                        progress = min(1, max(0, value.location.x / width))
                    }
                    .onEnded { _ in
                        onScrubbing(false)
                    }
            )
        }
        .frame(height: 86)
        .accessibilityLabel(Text("Day timeline"))
        .accessibilityValue(Text(WeatherCycle.formatTime(WeatherCycle.hour(fromDayProgress: progress))))
    }

    private var thumbView: some View {
        ZStack {
            Circle()
                .fill(isNight ? Color.white : Color(red: 1.0, green: 0.82, blue: 0.22))
                .frame(width: 28, height: 28)
                .shadow(color: .black.opacity(0.18), radius: 4, y: 1)
            Image(systemName: isNight ? "moon.fill" : "sun.max.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(isNight ? Color(red: 0.18, green: 0.2, blue: 0.35) : Color(red: 0.55, green: 0.32, blue: 0.05))
        }
    }

    private func labels(width: CGFloat, height: CGFloat) -> some View {
        let items: [(Double, String)] = [
            (0, String(localized: "6 AM")),
            (0.25, String(localized: "Noon")),
            (0.5, String(localized: "6 PM")),
            (0.75, String(localized: "Midnight"))
        ]
        return ZStack {
            ForEach(items, id: \.1) { item in
                Text(item.1)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(ink.opacity(0.7))
                    .position(x: min(width - 22, max(22, CGFloat(item.0) * width)), y: height - 6)
            }
        }
    }

    private func wavePath(width: CGFloat, height: CGFloat) -> Path {
        var path = Path()
        let steps = 48
        for i in 0...steps {
            let t = Double(i) / Double(steps)
            let p = point(for: t, width: width, height: height)
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        return path
    }

    private func point(for progress: Double, width: CGFloat, height: CGFloat) -> CGPoint {
        let x = CGFloat(progress) * width
        let mid = height * 0.34
        let amp = height * 0.18
        let y = mid + sin(progress * .pi * 2) * amp
        return CGPoint(x: x, y: y)
    }
}
#endif
