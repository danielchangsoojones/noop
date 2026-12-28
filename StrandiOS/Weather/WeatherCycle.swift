#if os(iOS)
import SwiftUI
import UIKit

/// Simulated 24-hour Mexico City weather. No network: every value is a keyed interpolation
/// of a realistic high-altitude day (mild mornings, warm afternoons, classic late rain).
struct WeatherSnapshot: Equatable {
    /// Hour of day in 0..<24, including fractional minutes.
    var hour: Double
    var temperatureC: Int
    var flavor: String
    /// 0 = dry, 1 = full late-afternoon shower.
    var rain: Double
    /// 0 = clear, 1 = heavy cloud cover.
    var clouds: Double
    /// 0 = daylight materials, 1 = full night emission.
    var nightLights: Double
    /// 0 = dry matte streets, 1 = glossy wet pavement.
    var wetness: Double
    var skyTop: Color
    var skyBottom: Color
    var ink: Color
    var isNight: Bool
    var starOpacity: Double

    var temperatureLabel: String { "\(temperatureC)°" }

    var timeLabel: String {
        WeatherCycle.formatTime(hour)
    }
}

/// Keyframe tables and interpolation for the Mexico City day cycle.
enum WeatherCycle {
    /// Play-day duration for a full 24-hour loop, in seconds.
    static let playDuration: Double = 16

    /// Default hero hour: late morning, crisp sun over Reforma.
    static let defaultHour: Double = 10.5

    static func snapshot(at hour: Double) -> WeatherSnapshot {
        let h = wrappedHour(hour)
        let rain = rainAmount(at: h)
        let clouds = cloudAmount(at: h)
        let night = nightAmount(at: h)
        let wet = min(1, rain * 1.05 + wetHold(at: h))
        let sky = skyColors(at: h)
        let lum = luminance(of: sky.top) * 0.55 + luminance(of: sky.bottom) * 0.45
        let ink: Color = lum > 0.52 ? Color(red: 0.08, green: 0.09, blue: 0.12) : Color.white
        return WeatherSnapshot(
            hour: h,
            temperatureC: Int(temperature(at: h).rounded()),
            flavor: flavor(at: h, rain: rain),
            rain: rain,
            clouds: clouds,
            nightLights: night,
            wetness: wet,
            skyTop: sky.top,
            skyBottom: sky.bottom,
            ink: ink,
            isNight: night > 0.55,
            starOpacity: max(0, night - 0.35) / 0.65
        )
    }

    /// Progress 0...1 along the scrubber, where 0 is 6 AM and 1 wraps back to 6 AM.
    static func hour(fromDayProgress progress: Double) -> Double {
        wrappedHour(6 + progress * 24)
    }

    static func dayProgress(fromHour hour: Double) -> Double {
        let shifted = wrappedHour(hour) - 6
        let wrapped = shifted < 0 ? shifted + 24 : shifted
        return wrapped / 24
    }

    static func wrappedHour(_ hour: Double) -> Double {
        var h = hour.truncatingRemainder(dividingBy: 24)
        if h < 0 { h += 24 }
        return h
    }

    static func formatTime(_ hour: Double) -> String {
        let h = wrappedHour(hour)
        let totalMinutes = Int((h * 60).rounded()) % (24 * 60)
        let hr24 = totalMinutes / 60
        let minute = totalMinutes % 60
        let suffix = hr24 >= 12 ? "PM" : "AM"
        let hr12 = hr24 % 12 == 0 ? 12 : hr24 % 12
        return String(format: "%d:%02d %@", hr12, minute, suffix)
    }

    // MARK: - Keyframes

    private static func temperature(at hour: Double) -> Double {
        interpolate(hour, keys: [
            (0, 13), (5, 12), (7, 13), (10, 18), (13, 22),
            (15, 24), (17, 22), (18.5, 19), (20, 16), (22, 14), (24, 13)
        ])
    }

    private static func rainAmount(at hour: Double) -> Double {
        interpolate(hour, keys: [
            (0, 0), (16.4, 0), (17.2, 0.35), (17.8, 0.85),
            (19.4, 1), (20.4, 0.7), (21.2, 0.2), (21.8, 0), (24, 0)
        ])
    }

    private static func wetHold(at hour: Double) -> Double {
        interpolate(hour, keys: [
            (0, 0), (17.5, 0), (18, 0.4), (21.4, 0.55), (22.4, 0.15), (23.2, 0), (24, 0)
        ])
    }

    private static func cloudAmount(at hour: Double) -> Double {
        interpolate(hour, keys: [
            (0, 0.08), (6, 0.12), (10, 0.22), (13, 0.4),
            (16, 0.72), (18, 0.95), (20.5, 0.8), (22, 0.25), (24, 0.08)
        ])
    }

    private static func nightAmount(at hour: Double) -> Double {
        interpolate(hour, keys: [
            (0, 1), (5.2, 1), (6.4, 0.35), (7.2, 0),
            (17.4, 0), (18.3, 0.35), (19.2, 0.85), (20, 1), (24, 1)
        ])
    }

    private static func flavor(at hour: Double, rain: Double) -> String {
        if rain > 0.55 {
            return String(localized: "Raining. Good night for tacos al pastor.")
        }
        if hour >= 16.2 && hour < 17.6 {
            return String(localized: "Rain from 6. Grab a jacket.")
        }
        if hour >= 21.6 || hour < 5 {
            return String(localized: "Clear midnight over Reforma.")
        }
        if hour >= 5 && hour < 8.5 {
            return String(localized: "Crisp morning. Coffee in Roma Norte.")
        }
        if hour >= 8.5 && hour < 15.5 {
            return String(localized: "Warm sun. Jacarandas in bloom.")
        }
        if hour >= 19.2 && hour < 21.6 {
            return String(localized: "Clearing over Reforma.")
        }
        return String(localized: "Clouds over the valley.")
    }

    private static func skyColors(at hour: Double) -> (top: Color, bottom: Color) {
        let keys: [(Double, SIMD3<Double>, SIMD3<Double>)] = [
            (0.0, rgb(0.05, 0.06, 0.16), rgb(0.10, 0.09, 0.24)),
            (5.0, rgb(0.18, 0.22, 0.42), rgb(0.72, 0.48, 0.52)),
            (6.5, rgb(0.42, 0.62, 0.86), rgb(0.96, 0.78, 0.62)),
            (8.5, rgb(0.29, 0.62, 0.90), rgb(0.78, 0.90, 0.98)),
            (12.0, rgb(0.22, 0.55, 0.86), rgb(0.72, 0.88, 0.97)),
            (15.5, rgb(0.28, 0.52, 0.78), rgb(0.93, 0.82, 0.62)),
            (17.4, rgb(0.86, 0.42, 0.38), rgb(0.98, 0.70, 0.42)),
            (18.4, rgb(0.62, 0.28, 0.48), rgb(0.92, 0.48, 0.42)),
            (19.4, rgb(0.28, 0.22, 0.40), rgb(0.55, 0.32, 0.42)),
            (21.0, rgb(0.10, 0.10, 0.26), rgb(0.16, 0.14, 0.34)),
            (24.0, rgb(0.05, 0.06, 0.16), rgb(0.10, 0.09, 0.24))
        ]
        let h = wrappedHour(hour)
        var i = 0
        while i < keys.count - 1 && keys[i + 1].0 < h { i += 1 }
        let a = keys[i]
        let b = keys[min(i + 1, keys.count - 1)]
        let span = max(0.0001, b.0 - a.0)
        let t = smooth((h - a.0) / span)
        return (color(mix(a.1, b.1, t)), color(mix(a.2, b.2, t)))
    }

    private static func interpolate(_ hour: Double, keys: [(Double, Double)]) -> Double {
        let h = wrappedHour(hour)
        var i = 0
        while i < keys.count - 1 && keys[i + 1].0 < h { i += 1 }
        let a = keys[i]
        let b = keys[min(i + 1, keys.count - 1)]
        let span = max(0.0001, b.0 - a.0)
        let t = smooth((h - a.0) / span)
        return a.1 + (b.1 - a.1) * t
    }

    private static func smooth(_ t: Double) -> Double {
        let x = min(1, max(0, t))
        return x * x * (3 - 2 * x)
    }

    private static func rgb(_ r: Double, _ g: Double, _ b: Double) -> SIMD3<Double> {
        SIMD3(r, g, b)
    }

    private static func mix(_ a: SIMD3<Double>, _ b: SIMD3<Double>, _ t: Double) -> SIMD3<Double> {
        a + (b - a) * t
    }

    private static func color(_ v: SIMD3<Double>) -> Color {
        Color(red: v.x, green: v.y, blue: v.z)
    }

    private static func luminance(of color: Color) -> Double {
        let ui = UIColor(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return 0.2126 * Double(r) + 0.7152 * Double(g) + 0.0722 * Double(b)
    }
}
#endif
