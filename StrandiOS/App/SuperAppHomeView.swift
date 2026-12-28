#if os(iOS)
import SwiftUI
import StrandDesign

/// Super App home: a titled launcher with a 2-column card grid and no tab bar.
struct SuperAppHomeView: View {
    let miniApps: [SuperAppMiniApp]
    let onOpen: (SuperAppMiniApp) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: NoopMetrics.gap),
        GridItem(.flexible(), spacing: NoopMetrics.gap)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NoopMetrics.sectionGap) {
                header
                LazyVGrid(columns: columns, spacing: NoopMetrics.gap) {
                    ForEach(miniApps) { app in
                        Button {
                            onOpen(app)
                        } label: {
                            SuperAppMiniAppCard(app: app)
                        }
                        .buttonStyle(StrandPressableButtonStyle())
                        .accessibilityLabel(Text(app.title))
                        .accessibilityHint(Text(app.subtitle))
                        .accessibilityIdentifier(app.id == .weather ? "weather-tile" : "mini-app-\(app.id.rawValue)")
                    }
                }
            }
            .screenPadding()
            .padding(.top, NoopMetrics.space6)
            .padding(.bottom, NoopMetrics.space8)
        }
        .background(StrandPalette.surfaceBase.ignoresSafeArea())
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space2) {
            Text("Daniel's Super App")
                .font(StrandFont.title1)
                .foregroundStyle(StrandPalette.textPrimary)
            Text("Mini-apps")
                .font(StrandFont.subhead)
                .foregroundStyle(StrandPalette.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// One launcher tile. NOOP uses the existing brand mark; later mini-apps can fall back
/// to the catalog SF Symbol until they ship their own icon.
private struct SuperAppMiniAppCard: View {
    let app: SuperAppMiniApp

    var body: some View {
        StrandCard(padding: NoopMetrics.cardPadding, cornerRadius: NoopMetrics.cardRadius) {
            VStack(alignment: .leading, spacing: NoopMetrics.cardInnerSpacing) {
                icon
                Text(app.title)
                    .font(StrandFont.headline)
                    .foregroundStyle(StrandPalette.textPrimary)
                    .lineLimit(1)
                Text(app.subtitle)
                    .font(StrandFont.caption)
                    .foregroundStyle(StrandPalette.textSecondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(
                maxWidth: .infinity,
                minHeight: app.id == .weather ? 168 : NoopMetrics.keyMetricTileHeight,
                alignment: .topLeading
            )
        }
    }

    @ViewBuilder
    private var icon: some View {
        if app.id == .noop {
            BrandMark(size: 44)
        } else if app.id == .weather {
            WeatherTilePreview()
        } else {
            Image(systemName: app.systemImage)
                .font(StrandFont.title2)
                .foregroundStyle(StrandPalette.accent)
                .frame(width: 44, height: 44)
        }
    }
}

/// Compact chrome above an open mini-app so the wearer can return to the Super App
/// home without covering NOOP's tab bar or in-screen headers.
struct SuperAppMiniAppChrome: View {
    let miniAppTitle: LocalizedStringKey
    let onHome: () -> Void

    var body: some View {
        HStack(spacing: NoopMetrics.space2) {
            Button(action: onHome) {
                HStack(spacing: NoopMetrics.space1) {
                    Image(systemName: "square.grid.2x2")
                    Text("Home")
                }
                .font(StrandFont.subhead)
                .foregroundStyle(StrandPalette.accent)
            }
            .accessibilityLabel(Text("Return to Daniel's Super App"))

            Spacer(minLength: NoopMetrics.space2)

            Text(miniAppTitle)
                .font(StrandFont.caption)
                .foregroundStyle(StrandPalette.textSecondary)
                .lineLimit(1)
        }
        .padding(.horizontal, NoopMetrics.screenHPadding)
        .padding(.vertical, NoopMetrics.space2)
        .frame(maxWidth: .infinity)
        .background(StrandPalette.surfaceBase)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(StrandPalette.hairline)
                .frame(height: NoopMetrics.hairlineWidth)
        }
    }
}

#if DEBUG
#Preview("Super App home") {
    SuperAppHomeView(miniApps: SuperAppCatalog.miniApps, onOpen: { _ in })
        .preferredColorScheme(.dark)
}
#endif
#endif
