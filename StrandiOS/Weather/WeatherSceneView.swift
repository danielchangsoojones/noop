#if os(iOS)
import SwiftUI
import SceneKit

/// Transparent SceneKit host for the Mexico City diorama. Gestures stay inside SceneKit
/// so SwiftUI overlays (header, scrubber) keep their own hits.
struct WeatherSceneView: UIViewRepresentable {
    let snapshot: WeatherSnapshot
    let resetToken: Int
    var onCameraMoved: (Bool) -> Void

    func makeCoordinator() -> WeatherSceneController {
        WeatherSceneController()
    }

    func makeUIView(context: Context) -> SCNView {
        context.coordinator.onCameraMoved = onCameraMoved
        context.coordinator.apply(snapshot)
        return context.coordinator.sceneView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        context.coordinator.onCameraMoved = onCameraMoved
        context.coordinator.apply(snapshot)
        if context.coordinator.lastResetToken != resetToken {
            context.coordinator.lastResetToken = resetToken
            if resetToken > 0 {
                context.coordinator.resetCamera()
            }
        }
    }
}
#endif
