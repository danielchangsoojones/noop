#if os(iOS)
import SwiftUI
import StrandDesign

/// iOS root for Daniel's Super App. Launch lands on the mini-app launcher; opening NOOP
/// hosts the existing `iOSRootView` (tab bar, onboarding, Terms, What's New, BLE, HealthKit).
struct SuperAppRootView: View {
    @EnvironmentObject private var session: SuperAppSession
    @EnvironmentObject private var homeScreenQuickActions: HomeScreenQuickActionSceneDelegate

    var body: some View {
        Group {
            if SuperAppLaunch.bypassLauncher {
                noopMiniApp
            } else if session.openMiniAppID == .weather {
                WeatherMiniAppView {
                    session.returnToLauncher()
                }
            } else if let openID = session.openMiniAppID {
                miniAppHost(openID)
            } else {
                SuperAppHomeView(miniApps: SuperAppCatalog.miniApps) { app in
                    session.open(app.id)
                }
            }
        }
        .onAppear(perform: openNoopIfExternalActionPending)
        .onChange(of: homeScreenQuickActions.pendingAction) { _, _ in
            openNoopIfExternalActionPending()
        }
    }

    @ViewBuilder
    private func miniAppHost(_ id: SuperAppMiniApp.ID) -> some View {
        let title = SuperAppCatalog.miniApp(id: id)?.title ?? "NOOP"
        VStack(spacing: 0) {
            SuperAppMiniAppChrome(miniAppTitle: title) {
                session.returnToLauncher()
            }
            switch id {
            case .noop:
                noopMiniApp
            case .weather:
                WeatherMiniAppView {
                    session.returnToLauncher()
                }
            }
        }
        .background(StrandPalette.surfaceBase.ignoresSafeArea())
    }

    /// The existing NOOP iOS experience, including first-run gates. Kept intact so
    /// opening the NOOP tile is the same app the tab-bar launch used to show.
    private var noopMiniApp: some View {
        iOSRootView()
    }

    /// Home Screen quick actions belong to NOOP. If one is pending while the launcher
    /// is showing, open the NOOP mini-app so `RootTabView` can present the destination.
    private func openNoopIfExternalActionPending() {
        guard homeScreenQuickActions.pendingAction != nil else { return }
        session.open(.noop)
    }
}
#endif
