#if os(iOS)
import SwiftUI

/// Full-bleed Mexico City tiny-world weather mini-app. Simulated cycle only — no live API.
struct WeatherMiniAppView: View {
    let onHome: () -> Void

    @State private var hour: Double = WeatherCycle.defaultHour
    @State private var isPlaying = false
    @State private var isScrubbing = false
    @State private var cameraAway = false
    @State private var resetToken = 0
    @State private var playAnchor: Date?
    @State private var playStartHour: Double = WeatherCycle.defaultHour

    private var snapshot: WeatherSnapshot { WeatherCycle.snapshot(at: hour) }
    private var progress: Binding<Double> {
        Binding(
            get: { WeatherCycle.dayProgress(fromHour: hour) },
            set: { hour = WeatherCycle.hour(fromDayProgress: $0) }
        )
    }

    var body: some View {
        let snap = snapshot
        ZStack {
            LinearGradient(
                colors: [snap.skyTop, snap.skyBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.25), value: snap.hour)

            starField(opacity: snap.starOpacity)

            WeatherSceneView(snapshot: snap, resetToken: resetToken) { away in
                cameraAway = away
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)

            VStack(spacing: 0) {
                header(snap)
                Spacer()
                    .allowsHitTesting(false)
                if cameraAway {
                    resetButton
                        .padding(.bottom, 8)
                        .transition(.opacity.combined(with: .scale))
                }
                bottomBar(snap)
            }
            .padding(.horizontal, 22)
            .padding(.top, 8)
            .padding(.bottom, 10)
        }
        .preferredColorScheme(snap.isNight ? .dark : .light)
        .onReceive(Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()) { now in
            guard isPlaying, !isScrubbing, let anchor = playAnchor else { return }
            let elapsed = now.timeIntervalSince(anchor)
            let startHour = playStartHour
            hour = WeatherCycle.wrappedHour(startHour + (elapsed / WeatherCycle.playDuration) * 24)
        }
        .accessibilityElement(children: .contain)
    }

    private func header(_ snap: WeatherSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Button(action: onHome) {
                HStack(spacing: 6) {
                    Image(systemName: "square.grid.2x2")
                    Text("Home")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(snap.ink)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(.ultraThinMaterial, in: Capsule())
            }
            .accessibilityLabel(Text("Return to Daniel's Super App"))
            .accessibilityIdentifier("weather-home")

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Mexico City")
                        .font(.system(size: 34, weight: .heavy))
                        .foregroundStyle(snap.ink)
                    Text(snap.flavor)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(snap.ink.opacity(0.82))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 12)
                Text(snap.temperatureLabel)
                    .font(.system(size: 44, weight: .heavy))
                    .foregroundStyle(snap.ink)
                    .monospacedDigit()
            }
        }
    }

    private func bottomBar(_ snap: WeatherSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(snap.timeLabel)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(snap.ink)
                    .monospacedDigit()
                Spacer()
                Button {
                    if isPlaying {
                        isPlaying = false
                        playAnchor = nil
                    } else {
                        playStartHour = hour
                        playAnchor = Date()
                        isPlaying = true
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        Text(isPlaying ? String(localized: "Pause") : String(localized: "Play day"))
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.white, in: Capsule())
                }
                .accessibilityIdentifier("weather-play")
            }

            WeatherDayScrubber(
                progress: progress,
                ink: snap.ink,
                isNight: snap.isNight,
                onScrubbing: { scrubbing in
                    isScrubbing = scrubbing
                    if scrubbing {
                        isPlaying = false
                        playAnchor = nil
                    }
                }
            )
        }
        .padding(.bottom, 6)
    }

    private var resetButton: some View {
        HStack {
            Spacer()
            Button {
                resetToken += 1
                cameraAway = false
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(snapshot.ink)
                    .frame(width: 36, height: 36)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .accessibilityLabel(Text("Reset camera"))
        }
    }

    private func starField(opacity: Double) -> some View {
        Canvas { context, size in
            guard opacity > 0.02 else { return }
            var rng = SeededRandom(seed: 17)
            for _ in 0..<42 {
                let x = rng.next() * size.width
                let y = rng.next() * size.height * 0.55
                let r = 0.6 + rng.next() * 1.3
                let rect = CGRect(x: x, y: y, width: r, height: r)
                context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(opacity * (0.45 + rng.next() * 0.55))))
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

/// Tiny LCG so the star field stays stable across frames.
private struct SeededRandom {
    var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 1 : seed }
    mutating func next() -> CGFloat {
        state = state &* 6364136223846793005 &+ 1
        return CGFloat(state % 10_000) / 10_000
    }
}
#endif
