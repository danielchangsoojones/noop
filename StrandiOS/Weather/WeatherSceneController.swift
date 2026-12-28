#if os(iOS)
import SceneKit
import UIKit

/// Owns the SceneKit view, orbit camera, and per-hour lighting / weather updates.
final class WeatherSceneController: NSObject {
    let sceneView: SCNView
    private let scene: SCNScene
    private var yaw: Float = .pi / 4
    private var pitch: Float = 0.72
    private var orthoScale: Double = 10.4
    private let defaultYaw: Float = .pi / 4
    private let defaultPitch: Float = 0.72
    private let defaultScale: Double = 10.4
    private var lastHour: Double = -1
    var lastResetToken = 0
    var onCameraMoved: ((Bool) -> Void)?

    override init() {
        scene = WeatherDiorama.makeScene()
        sceneView = SCNView(frame: .zero)
        super.init()
        sceneView.scene = scene
        sceneView.backgroundColor = .clear
        sceneView.isOpaque = false
        sceneView.autoenablesDefaultLighting = false
        sceneView.allowsCameraControl = false
        sceneView.antialiasingMode = .multisampling4X
        sceneView.preferredFramesPerSecond = 60
        sceneView.isAccessibilityElement = false
        sceneView.accessibilityElementsHidden = true
        sceneView.pointOfView = scene.rootNode.childNode(withName: WeatherDiorama.cameraName, recursively: true)
        applyCamera(animated: false)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        sceneView.addGestureRecognizer(pan)
        sceneView.addGestureRecognizer(pinch)
    }

    func apply(_ snapshot: WeatherSnapshot) {
        lastHour = snapshot.hour
        updateSun(hour: snapshot.hour, night: snapshot.nightLights, rain: snapshot.rain)
        updateNightLights(snapshot.nightLights)
        updateRain(snapshot.rain)
        updateClouds(hour: snapshot.hour, cover: snapshot.clouds, rain: snapshot.rain)
        updateWetness(snapshot.wetness)
        updateWindows(night: snapshot.nightLights)
    }

    func resetCamera() {
        yaw = defaultYaw
        pitch = defaultPitch
        orthoScale = defaultScale
        applyCamera(animated: true)
        onCameraMoved?(false)
    }

    var isAwayFromHero: Bool {
        abs(yaw - defaultYaw) > 0.04 || abs(pitch - defaultPitch) > 0.04 || abs(orthoScale - defaultScale) > 0.15
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let t = gesture.translation(in: sceneView)
        yaw -= Float(t.x) * 0.008
        pitch += Float(t.y) * 0.006
        pitch = min(1.15, max(0.28, pitch))
        gesture.setTranslation(.zero, in: sceneView)
        applyCamera(animated: false)
        onCameraMoved?(isAwayFromHero)
    }

    @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        orthoScale /= Double(gesture.scale)
        orthoScale = min(14.0, max(6.0, orthoScale))
        gesture.scale = 1
        applyCamera(animated: false)
        onCameraMoved?(isAwayFromHero)
    }

    private func applyCamera(animated: Bool) {
        guard let camera = scene.rootNode.childNode(withName: WeatherDiorama.cameraName, recursively: true) else { return }
        let radius: Float = 11.2
        let y = 1.1 + sin(pitch) * radius * 0.72
        let planar = cos(pitch) * radius
        let x = sin(yaw) * planar
        let z = cos(yaw) * planar
        let updates = {
            camera.position = SCNVector3(x, y, z)
            camera.look(at: SCNVector3(0, 0.7, 0))
            camera.camera?.orthographicScale = self.orthoScale
        }
        if animated {
            SCNTransaction.begin()
            SCNTransaction.animationDuration = 0.45
            SCNTransaction.animationTimingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            updates()
            SCNTransaction.commit()
        } else {
            updates()
        }
    }

    private func updateSun(hour: Double, night: Double, rain: Double) {
        guard let sunNode = scene.rootNode.childNode(withName: WeatherDiorama.sunName, recursively: true),
              let ambientNode = scene.rootNode.childNode(withName: WeatherDiorama.ambientName, recursively: true)
        else { return }

        // 6 AM at the east horizon, noon overhead, 6 PM west, night below.
        let t = (hour - 6) / 12
        let angle = Float(t * .pi)
        let radius: Float = 10
        let x = cos(angle) * radius
        let y = max(-2, sin(angle) * radius)
        let z: Float = 3.5
        sunNode.position = SCNVector3(x, y, z)
        sunNode.look(at: SCNVector3Zero)

        let daylight = max(0, 1 - night)
        let stormDim = 1 - rain * 0.45
        sunNode.light?.intensity = CGFloat(180 + 820 * daylight * stormDim)
        if night > 0.55 {
            sunNode.light?.color = UIColor(red: 0.55, green: 0.62, blue: 0.85, alpha: 1)
            sunNode.light?.intensity = 220
        } else if hour > 16.5 && hour < 19.2 {
            sunNode.light?.color = UIColor(red: 1, green: 0.72, blue: 0.48, alpha: 1)
        } else {
            sunNode.light?.color = UIColor(red: 1, green: 0.97, blue: 0.90, alpha: 1)
        }
        sunNode.light?.castsShadow = daylight > 0.08

        ambientNode.light?.intensity = CGFloat(180 + 280 * daylight + 80 * night)
        if night > 0.5 {
            ambientNode.light?.color = UIColor(red: 0.35, green: 0.38, blue: 0.55, alpha: 1)
        } else if rain > 0.4 {
            ambientNode.light?.color = UIColor(red: 0.62, green: 0.64, blue: 0.70, alpha: 1)
        } else {
            ambientNode.light?.color = UIColor(red: 0.86, green: 0.90, blue: 0.95, alpha: 1)
        }
    }

    private func updateNightLights(_ night: Double) {
        scene.rootNode.enumerateChildNodes { node, _ in
            if node.name == "nightLamp" {
                node.light?.intensity = CGFloat(night * 42)
            }
            if node.name == "angelUplight" {
                node.light?.intensity = CGFloat(night * 28)
            }
            if node.name == "lampGlow", let material = node.geometry?.firstMaterial {
                material.emission.contents = UIColor(red: 1, green: 0.86, blue: 0.5, alpha: CGFloat(night))
            }
            if node.name == "awning", let material = node.geometry?.firstMaterial {
                material.emission.contents = UIColor(red: 0.7, green: 0.4, blue: 0.12, alpha: CGFloat(night * 0.7))
            }
            if node.name == "angelStatue", let material = node.geometry?.firstMaterial {
                material.emission.contents = UIColor(red: 0.55, green: 0.4, blue: 0.1, alpha: CGFloat(0.15 + night * 0.7))
            }
        }
        if let gold = scene.rootNode.childNode(withName: "angelStatue", recursively: true)?.geometry?.firstMaterial {
            gold.emission.contents = UIColor(red: 0.7, green: 0.5, blue: 0.12, alpha: CGFloat(0.12 + night * 0.45))
        }
    }

    private func updateWindows(night: Double) {
        scene.rootNode.enumerateChildNodes { node, _ in
            guard node.name == "window", let material = node.geometry?.firstMaterial else { return }
            let warm = UIColor(red: 1.0, green: 0.82, blue: 0.48, alpha: 1)
            material.emission.contents = warm.withAlphaComponent(CGFloat(night * 0.7))
            if night > 0.2 {
                material.diffuse.contents = UIColor(red: 0.95, green: 0.78, blue: 0.42, alpha: 1)
            } else {
                material.diffuse.contents = UIColor(red: 0.35, green: 0.48, blue: 0.58, alpha: 1)
            }
        }
    }

    private func updateRain(_ rain: Double) {
        guard let node = scene.rootNode.childNode(withName: WeatherDiorama.rainName, recursively: true),
              let system = node.particleSystems?.first else { return }
        system.birthRate = CGFloat(rain * 220)
    }

    private func updateClouds(hour: Double, cover: Double, rain: Double) {
        guard let group = scene.rootNode.childNode(withName: WeatherDiorama.cloudsName, recursively: true) else { return }
        group.opacity = CGFloat(min(1, 0.15 + cover))
        let drift = Float(hour * 0.18)
        for (i, cloud) in group.childNodes.enumerated() {
            let baseX: [Float] = [-2.2, 1.6, 0.2, -0.8]
            let x = baseX[i % baseX.count] + sin(drift + Float(i)) * 0.55
            cloud.position.x = x
            cloud.position.y = 4.6 + Float(i) * 0.12
            let gray = CGFloat(0.96 - rain * 0.28)
            cloud.enumerateChildNodes { puff, _ in
                puff.geometry?.firstMaterial?.diffuse.contents = UIColor(white: gray, alpha: 0.92)
            }
        }
    }

    private func updateWetness(_ wet: Double) {
        scene.rootNode.enumerateChildNodes { node, _ in
            guard node.name == "street", let material = node.geometry?.firstMaterial else { return }
            material.roughness.contents = 0.78 - wet * 0.62
            material.metalness.contents = 0.04 + wet * 0.35
            let dry = UIColor(red: 0.28, green: 0.29, blue: 0.31, alpha: 1)
            let wetColor = UIColor(red: 0.16, green: 0.17, blue: 0.20, alpha: 1)
            material.diffuse.contents = wet > 0.05 ? wetColor.withAlphaComponent(1) : dry
            if wet > 0.4 {
                material.diffuse.contents = UIColor(
                    red: 0.16 + (1 - wet) * 0.12,
                    green: 0.17 + (1 - wet) * 0.12,
                    blue: 0.20 + (1 - wet) * 0.11,
                    alpha: 1
                )
            }
        }
    }
}
#endif
