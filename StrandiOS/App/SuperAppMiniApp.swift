#if os(iOS)
import SwiftUI

/// One tile on Daniel's Super App home screen. New mini-apps register here so the launcher
/// stays a data list rather than a hard-coded set of views.
struct SuperAppMiniApp: Identifiable {
    /// Stable identity used by the launcher to open the matching host. Keep these values
    /// unchanged once shipped so a future deep link or persisted "last opened" key still resolves.
    enum ID: String, CaseIterable, Hashable {
        case noop
        case weather
    }

    let id: ID
    /// User-facing tile title. NOOP keeps its own name inside the Super App launcher.
    let title: LocalizedStringKey
    /// Short line under the title describing what the mini-app is for.
    let subtitle: LocalizedStringKey
    /// SF Symbol used when a mini-app has no custom mark. NOOP draws `BrandMark` instead.
    let systemImage: String
}

/// The Super App launcher registry. Add a mini-app by appending to `miniApps` and hosting
/// its root view in `SuperAppRootView`.
enum SuperAppCatalog {
    static let miniApps: [SuperAppMiniApp] = [
        SuperAppMiniApp(
            id: .noop,
            title: "NOOP",
            subtitle: "WHOOP Strap & Recovery",
            systemImage: "heart.circle"
        ),
        SuperAppMiniApp(
            id: .weather,
            title: "Weather",
            subtitle: "Mexico City",
            systemImage: "cloud.sun.fill"
        )
    ]

    static func miniApp(id: SuperAppMiniApp.ID) -> SuperAppMiniApp? {
        miniApps.first { $0.id == id }
    }
}

/// Session state for the Super App shell: which mini-app is open, if any.
/// Lives at the iOS app root so Home Screen quick actions, `noop://` links, and the
/// in-mini-app Home control all share one open/close path.
@MainActor
final class SuperAppSession: ObservableObject {
    @Published var openMiniAppID: SuperAppMiniApp.ID?

    var isShowingLauncher: Bool { openMiniAppID == nil }

    func open(_ id: SuperAppMiniApp.ID) {
        openMiniAppID = id
    }

    func returnToLauncher() {
        openMiniAppID = nil
    }
}

enum SuperAppLaunch {
    /// DEBUG screenshot / demo harnesses still expect the NOOP shell (or a single demo
    /// screen) on launch. Release always starts on the Super App home screen.
    static var bypassLauncher: Bool {
        #if DEBUG
        let args = CommandLine.arguments
        return args.contains("--demo-seed")
            || args.contains("--demo-screen")
            || args.contains("--demo-hour")
            || args.contains("--demo-sync")
        #else
        return false
        #endif
    }
}
#endif
