#if os(iOS)
import SceneKit
import UIKit

/// Builds the floating Mexico City miniature: Ángel roundabout, Roma/Centro blocks,
/// jacarandas, taco stand, and a distant volcanic ridge, all on a beveled square base.
enum WeatherDiorama {
    static let rootName = "diorama"
    static let sunName = "sunLight"
    static let ambientName = "ambientLight"
    static let rainName = "rain"
    static let cloudsName = "clouds"

    static func makeScene() -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor.clear

        let root = SCNNode()
        root.name = rootName
        scene.rootNode.addChildNode(root)

        addBase(to: root)
        addStreets(to: root)
        addAngel(to: root)
        addBuildings(to: root)
        addJacarandas(to: root)
        addLamps(to: root)
        addTacoStand(to: root)
        addHills(to: root)
        addClouds(to: scene.rootNode)
        addRain(to: scene.rootNode)
        addLights(to: scene.rootNode)
        addCamera(to: scene.rootNode)
        return scene
    }

    // MARK: - Base

    private static func addBase(to root: SCNNode) {
        let dirt = SCNBox(width: 8.4, height: 0.72, length: 8.4, chamferRadius: 0.08)
        dirt.chamferSegmentCount = 4
        dirt.materials = [
            painted(UIColor(red: 0.45, green: 0.32, blue: 0.22, alpha: 1), roughness: 0.92),
            painted(UIColor(red: 0.38, green: 0.26, blue: 0.18, alpha: 1), roughness: 0.95),
            painted(UIColor(red: 0.38, green: 0.26, blue: 0.18, alpha: 1), roughness: 0.95),
            painted(UIColor(red: 0.38, green: 0.26, blue: 0.18, alpha: 1), roughness: 0.95),
            painted(UIColor(red: 0.38, green: 0.26, blue: 0.18, alpha: 1), roughness: 0.95),
            painted(UIColor(red: 0.32, green: 0.22, blue: 0.15, alpha: 1), roughness: 0.95)
        ]
        let dirtNode = SCNNode(geometry: dirt)
        dirtNode.position = SCNVector3(0, -0.36, 0)
        dirtNode.name = "baseDirt"
        root.addChildNode(dirtNode)

        let grass = SCNBox(width: 8.15, height: 0.08, length: 8.15, chamferRadius: 0.04)
        grass.materials = [painted(UIColor(red: 0.42, green: 0.58, blue: 0.34, alpha: 1), roughness: 0.88)]
        let grassNode = SCNNode(geometry: grass)
        grassNode.position = SCNVector3(0, 0.02, 0)
        grassNode.name = "baseGrass"
        root.addChildNode(grassNode)

        let shadow = SCNCylinder(radius: 4.6, height: 0.02)
        shadow.materials = [painted(UIColor(white: 0, alpha: 0.22), roughness: 1)]
        shadow.materials.first?.transparency = 0.35
        shadow.materials.first?.writesToDepthBuffer = false
        let shadowNode = SCNNode(geometry: shadow)
        shadowNode.position = SCNVector3(0, -0.78, 0)
        shadowNode.name = "groundShadow"
        root.addChildNode(shadowNode)
    }

    private static func addStreets(to root: SCNNode) {
        let asphalt = painted(UIColor(red: 0.28, green: 0.29, blue: 0.31, alpha: 1), roughness: 0.78)
        asphalt.name = "asphalt"

        func road(width: CGFloat, length: CGFloat, x: Float, z: Float, yaw: Float = 0) {
            let box = SCNBox(width: width, height: 0.04, length: length, chamferRadius: 0.01)
            box.materials = [asphalt]
            let node = SCNNode(geometry: box)
            node.position = SCNVector3(x, 0.07, z)
            node.eulerAngles.y = yaw
            node.name = "street"
            root.addChildNode(node)
        }

        road(width: 1.35, length: 8.0, x: 0, z: 0)
        road(width: 8.0, length: 1.35, x: 0, z: 0)

        let ring = SCNTorus(ringRadius: 1.55, pipeRadius: 0.42)
        ring.materials = [asphalt]
        let ringNode = SCNNode(geometry: ring)
        ringNode.position = SCNVector3(0, 0.08, 0)
        ringNode.name = "street"
        root.addChildNode(ringNode)

        let plaza = SCNCylinder(radius: 1.12, height: 0.05)
        plaza.materials = [painted(UIColor(red: 0.72, green: 0.68, blue: 0.60, alpha: 1), roughness: 0.7)]
        let plazaNode = SCNNode(geometry: plaza)
        plazaNode.position = SCNVector3(0, 0.09, 0)
        plazaNode.name = "plaza"
        root.addChildNode(plazaNode)

        for i in 0..<8 {
            let stripe = SCNBox(width: 0.12, height: 0.012, length: 0.42, chamferRadius: 0)
            stripe.materials = [painted(.white, roughness: 0.55)]
            let node = SCNNode(geometry: stripe)
            let angle = Float(i) * (.pi / 4)
            node.position = SCNVector3(sin(angle) * 1.55, 0.11, cos(angle) * 1.55)
            node.eulerAngles.y = angle
            root.addChildNode(node)
        }

        for i in -3...3 where i != 0 {
            let stripe = SCNBox(width: 0.08, height: 0.01, length: 0.28, chamferRadius: 0)
            stripe.materials = [painted(UIColor(white: 0.92, alpha: 1), roughness: 0.5)]
            let a = SCNNode(geometry: stripe)
            a.position = SCNVector3(Float(i) * 0.85, 0.1, 0)
            root.addChildNode(a)
            let b = SCNNode(geometry: stripe)
            b.position = SCNVector3(0, 0.1, Float(i) * 0.85)
            b.eulerAngles.y = .pi / 2
            root.addChildNode(b)
        }
    }

    // MARK: - Ángel

    private static func addAngel(to root: SCNNode) {
        let marble = painted(UIColor(red: 0.93, green: 0.90, blue: 0.82, alpha: 1), roughness: 0.42)
        marble.name = "marble"
        let gold = metal(UIColor(red: 0.93, green: 0.74, blue: 0.28, alpha: 1))
        gold.name = "gold"
        gold.emission.contents = UIColor(red: 0.45, green: 0.32, blue: 0.08, alpha: 1)

        let steps: [(CGFloat, CGFloat, Float)] = [
            (0.72, 0.08, 0.14),
            (0.56, 0.08, 0.22),
            (0.40, 0.10, 0.31)
        ]
        for step in steps {
            let cyl = SCNCylinder(radius: step.0, height: step.1)
            cyl.materials = [marble]
            let node = SCNNode(geometry: cyl)
            node.position = SCNVector3(0, step.2, 0)
            root.addChildNode(node)
        }

        let column = SCNCylinder(radius: 0.13, height: 1.85)
        column.radialSegmentCount = 24
        column.materials = [marble]
        let columnNode = SCNNode(geometry: column)
        columnNode.position = SCNVector3(0, 1.28, 0)
        columnNode.name = "angelColumn"
        root.addChildNode(columnNode)

        for i in 0..<10 {
            let flute = SCNBox(width: 0.018, height: 1.78, length: 0.03, chamferRadius: 0.004)
            flute.materials = [painted(UIColor(red: 0.86, green: 0.82, blue: 0.72, alpha: 1), roughness: 0.4)]
            let node = SCNNode(geometry: flute)
            let angle = Float(i) / 10 * (.pi * 2)
            node.position = SCNVector3(sin(angle) * 0.13, 1.28, cos(angle) * 0.13)
            node.eulerAngles.y = angle
            root.addChildNode(node)
        }

        let capital = SCNCylinder(radius: 0.18, height: 0.08)
        capital.materials = [marble]
        let capitalNode = SCNNode(geometry: capital)
        capitalNode.position = SCNVector3(0, 2.24, 0)
        root.addChildNode(capitalNode)

        let body = SCNCapsule(capRadius: 0.07, height: 0.28)
        body.materials = [gold]
        let bodyNode = SCNNode(geometry: body)
        bodyNode.position = SCNVector3(0, 2.46, 0)
        bodyNode.name = "angelStatue"
        root.addChildNode(bodyNode)

        let head = SCNSphere(radius: 0.055)
        head.materials = [gold]
        let headNode = SCNNode(geometry: head)
        headNode.position = SCNVector3(0, 2.64, 0)
        root.addChildNode(headNode)

        for side: Float in [-1, 1] {
            let wing = SCNBox(width: 0.42, height: 0.05, length: 0.16, chamferRadius: 0.02)
            wing.materials = [gold]
            let node = SCNNode(geometry: wing)
            node.position = SCNVector3(side * 0.26, 2.52, 0)
            node.eulerAngles.z = side * 0.5
            node.eulerAngles.y = side * 0.15
            root.addChildNode(node)
        }

        let wreath = SCNTorus(ringRadius: 0.07, pipeRadius: 0.012)
        wreath.materials = [gold]
        let wreathNode = SCNNode(geometry: wreath)
        wreathNode.position = SCNVector3(0.08, 2.58, 0.04)
        wreathNode.eulerAngles.x = 0.6
        root.addChildNode(wreathNode)

        let uplight = SCNLight()
        uplight.type = .omni
        uplight.color = UIColor(red: 1, green: 0.86, blue: 0.55, alpha: 1)
        uplight.intensity = 0
        uplight.attenuationEndDistance = 2.4
        let uplightNode = SCNNode()
        uplightNode.light = uplight
        uplightNode.position = SCNVector3(0, 0.4, 0)
        uplightNode.name = "angelUplight"
        root.addChildNode(uplightNode)
    }

    // MARK: - Buildings

    private static func addBuildings(to root: SCNNode) {
        struct Spec {
            var x: Float
            var z: Float
            var w: CGFloat
            var d: CGFloat
            var h: CGFloat
            var color: UIColor
            var terrace: Bool
            var dome: Bool
        }

        let terracotta = UIColor(red: 0.78, green: 0.40, blue: 0.28, alpha: 1)
        let ochre = UIColor(red: 0.86, green: 0.64, blue: 0.32, alpha: 1)
        let cream = UIColor(red: 0.93, green: 0.86, blue: 0.72, alpha: 1)
        let rose = UIColor(red: 0.82, green: 0.50, blue: 0.46, alpha: 1)
        let sand = UIColor(red: 0.80, green: 0.70, blue: 0.52, alpha: 1)
        let clay = UIColor(red: 0.70, green: 0.36, blue: 0.30, alpha: 1)

        let specs: [Spec] = [
            Spec(x: -2.7, z: -2.6, w: 1.5, d: 1.3, h: 1.7, color: terracotta, terrace: true, dome: false),
            Spec(x: -2.85, z: 2.55, w: 1.35, d: 1.4, h: 1.35, color: ochre, terrace: true, dome: false),
            Spec(x: 2.7, z: -2.55, w: 1.45, d: 1.25, h: 1.9, color: cream, terrace: false, dome: true),
            Spec(x: 2.75, z: 2.5, w: 1.4, d: 1.35, h: 1.5, color: rose, terrace: true, dome: false),
            Spec(x: -2.55, z: 0.15, w: 1.15, d: 1.5, h: 1.15, color: sand, terrace: false, dome: false),
            Spec(x: 2.55, z: -0.1, w: 1.2, d: 1.45, h: 1.25, color: clay, terrace: true, dome: false),
            Spec(x: 0.15, z: -2.85, w: 1.55, d: 1.05, h: 1.05, color: ochre, terrace: false, dome: false),
            Spec(x: -0.2, z: 2.9, w: 1.5, d: 1.05, h: 1.2, color: cream, terrace: true, dome: false),
            Spec(x: -3.35, z: -0.9, w: 0.85, d: 0.9, h: 0.95, color: terracotta, terrace: false, dome: false),
            Spec(x: 3.35, z: 1.0, w: 0.8, d: 0.95, h: 1.05, color: sand, terrace: false, dome: false)
        ]

        for spec in specs {
            addBuilding(spec.x, spec.z, spec.w, spec.d, spec.h, spec.color, terrace: spec.terrace, dome: spec.dome, to: root)
        }
    }

    private static func addBuilding(
        _ x: Float, _ z: Float, _ w: CGFloat, _ d: CGFloat, _ h: CGFloat,
        _ color: UIColor, terrace: Bool, dome: Bool, to root: SCNNode
    ) {
        let body = SCNBox(width: w, height: h, length: d, chamferRadius: 0.03)
        body.materials = [painted(color, roughness: 0.72)]
        let node = SCNNode(geometry: body)
        node.position = SCNVector3(x, Float(h) / 2 + 0.06, z)
        node.name = "building"
        root.addChildNode(node)

        let trim = SCNBox(width: w + 0.06, height: 0.06, length: d + 0.06, chamferRadius: 0.01)
        trim.materials = [painted(color.darker(0.12), roughness: 0.65)]
        let trimNode = SCNNode(geometry: trim)
        trimNode.position = SCNVector3(x, Float(h) + 0.08, z)
        root.addChildNode(trimNode)

        addWindows(on: node, width: w, depth: d, height: h, color: color)

        if terrace {
            let rail = SCNBox(width: w * 0.72, height: 0.08, length: d * 0.72, chamferRadius: 0.01)
            rail.materials = [painted(UIColor(white: 0.85, alpha: 1), roughness: 0.5)]
            let railNode = SCNNode(geometry: rail)
            railNode.position = SCNVector3(x, Float(h) + 0.16, z)
            root.addChildNode(railNode)
        }

        if dome {
            let cupola = SCNSphere(radius: 0.28)
            cupola.materials = [painted(UIColor(red: 0.55, green: 0.62, blue: 0.58, alpha: 1), roughness: 0.4)]
            let cupolaNode = SCNNode(geometry: cupola)
            cupolaNode.position = SCNVector3(x, Float(h) + 0.28, z)
            cupolaNode.scale = SCNVector3(1, 0.72, 1)
            root.addChildNode(cupolaNode)
            let tip = SCNCylinder(radius: 0.03, height: 0.16)
            tip.materials = [metal(UIColor(red: 0.85, green: 0.7, blue: 0.3, alpha: 1))]
            let tipNode = SCNNode(geometry: tip)
            tipNode.position = SCNVector3(x, Float(h) + 0.52, z)
            root.addChildNode(tipNode)
        }
    }

    private static func addWindows(on building: SCNNode, width: CGFloat, depth: CGFloat, height: CGFloat, color: UIColor) {
        let cols = max(2, Int(width / 0.38))
        let rows = max(2, Int(height / 0.42))
        let glass = painted(UIColor(red: 0.35, green: 0.48, blue: 0.58, alpha: 1), roughness: 0.18)
        glass.name = "window"
        glass.emission.contents = UIColor.black

        for row in 0..<rows {
            for col in 0..<cols {
                let wx = -Float(width) / 2 + 0.22 + Float(col) * Float(width - 0.3) / Float(max(cols - 1, 1))
                let wy = -Float(height) / 2 + 0.28 + Float(row) * Float(height - 0.4) / Float(max(rows - 1, 1))
                for face in 0..<2 {
                    let pane = SCNBox(width: 0.16, height: 0.2, length: 0.03, chamferRadius: 0.005)
                    pane.materials = [glass]
                    let node = SCNNode(geometry: pane)
                    if face == 0 {
                        node.position = SCNVector3(wx, wy, Float(depth) / 2 + 0.01)
                    } else {
                        node.position = SCNVector3(Float(width) / 2 + 0.01, wy, wx * Float(depth / width))
                        node.eulerAngles.y = .pi / 2
                    }
                    node.name = "window"
                    building.addChildNode(node)
                }
            }
        }
        _ = color
    }

    // MARK: - Trees, lamps, taco stand, hills

    private static func addJacarandas(to root: SCNNode) {
        let spots: [(Float, Float, Float)] = [
            (-1.9, -1.7, 1.0), (1.85, -1.75, 0.92), (-1.8, 1.85, 1.05),
            (1.9, 1.8, 0.88), (-3.3, 1.6, 0.8), (3.25, -1.5, 0.84),
            (-0.9, -3.35, 0.78), (1.1, 3.3, 0.82), (-3.4, -2.0, 0.7),
            (3.3, 2.9, 0.74)
        ]
        for (i, spot) in spots.enumerated() {
            addJacaranda(x: spot.0, z: spot.1, scale: spot.2, seed: i, to: root)
        }
    }

    private static func addJacaranda(x: Float, z: Float, scale: Float, seed: Int, to root: SCNNode) {
        let trunk = SCNCylinder(radius: 0.045, height: 0.55)
        trunk.materials = [painted(UIColor(red: 0.38, green: 0.26, blue: 0.16, alpha: 1), roughness: 0.9)]
        let trunkNode = SCNNode(geometry: trunk)
        trunkNode.position = SCNVector3(x, 0.34, z)
        trunkNode.scale = SCNVector3(scale, scale, scale)
        root.addChildNode(trunkNode)

        let purples: [UIColor] = [
            UIColor(red: 0.62, green: 0.38, blue: 0.78, alpha: 1),
            UIColor(red: 0.72, green: 0.46, blue: 0.86, alpha: 1),
            UIColor(red: 0.54, green: 0.32, blue: 0.70, alpha: 1)
        ]
        let offsets: [(Float, Float, Float, Float)] = [
            (0, 0.72, 0, 0.28),
            (0.16, 0.64, 0.08, 0.2),
            (-0.14, 0.66, -0.1, 0.18),
            (0.04, 0.82, -0.12, 0.16)
        ]
        for (j, off) in offsets.enumerated() {
            let bloom = SCNSphere(radius: CGFloat(off.3))
            bloom.materials = [painted(purples[(seed + j) % purples.count], roughness: 0.8)]
            let node = SCNNode(geometry: bloom)
            node.position = SCNVector3(x + off.0 * scale, off.1 * scale + 0.08, z + off.2 * scale)
            node.scale = SCNVector3(scale, scale * 0.85, scale)
            root.addChildNode(node)
        }
    }

    private static func addLamps(to root: SCNNode) {
        let spots: [(Float, Float)] = [
            (-1.15, -1.15), (1.15, -1.15), (-1.15, 1.15), (1.15, 1.15),
            (-2.2, 0.85), (2.2, -0.85), (0.85, -2.2), (-0.85, 2.2)
        ]
        for spot in spots {
            let pole = SCNCylinder(radius: 0.025, height: 0.7)
            pole.materials = [painted(UIColor(white: 0.18, alpha: 1), roughness: 0.4)]
            let poleNode = SCNNode(geometry: pole)
            poleNode.position = SCNVector3(spot.0, 0.42, spot.1)
            root.addChildNode(poleNode)

            let bulb = SCNSphere(radius: 0.055)
            let glow = painted(UIColor(red: 1, green: 0.92, blue: 0.7, alpha: 1), roughness: 0.3)
            glow.name = "lampGlow"
            glow.emission.contents = UIColor.black
            bulb.materials = [glow]
            let bulbNode = SCNNode(geometry: bulb)
            bulbNode.position = SCNVector3(spot.0, 0.8, spot.1)
            bulbNode.name = "lampGlow"
            root.addChildNode(bulbNode)

            let light = SCNLight()
            light.type = .omni
            light.color = UIColor(red: 1, green: 0.88, blue: 0.62, alpha: 1)
            light.intensity = 0
            light.attenuationEndDistance = 1.7
            let lightNode = SCNNode()
            lightNode.light = light
            lightNode.position = SCNVector3(spot.0, 0.82, spot.1)
            lightNode.name = "nightLamp"
            root.addChildNode(lightNode)
        }
    }

    private static func addTacoStand(to root: SCNNode) {
        let cart = SCNBox(width: 0.92, height: 0.46, length: 0.55, chamferRadius: 0.03)
        cart.materials = [painted(UIColor(red: 0.85, green: 0.22, blue: 0.18, alpha: 1), roughness: 0.55)]
        let cartNode = SCNNode(geometry: cart)
        cartNode.position = SCNVector3(-2.15, 0.32, 1.15)
        root.addChildNode(cartNode)

        let counter = SCNBox(width: 0.96, height: 0.05, length: 0.58, chamferRadius: 0.01)
        counter.materials = [painted(UIColor(red: 0.92, green: 0.86, blue: 0.7, alpha: 1), roughness: 0.5)]
        let counterNode = SCNNode(geometry: counter)
        counterNode.position = SCNVector3(-2.15, 0.57, 1.15)
        root.addChildNode(counterNode)

        let colors: [UIColor] = [
            UIColor(red: 0.95, green: 0.78, blue: 0.18, alpha: 1),
            UIColor(red: 0.90, green: 0.28, blue: 0.22, alpha: 1),
            UIColor(red: 0.18, green: 0.55, blue: 0.38, alpha: 1),
            UIColor(red: 0.95, green: 0.78, blue: 0.18, alpha: 1)
        ]
        for (i, color) in colors.enumerated() {
            let stripe = SCNBox(width: 0.24, height: 0.04, length: 0.68, chamferRadius: 0.005)
            let mat = painted(color, roughness: 0.5)
            mat.name = "awning"
            mat.emission.contents = UIColor.black
            stripe.materials = [mat]
            let node = SCNNode(geometry: stripe)
            node.position = SCNVector3(-2.51 + Float(i) * 0.24, 0.92, 1.15)
            node.eulerAngles.x = -0.18
            node.name = "awning"
            root.addChildNode(node)
        }

        for x: Float in [-2.45, -1.85] {
            let post = SCNCylinder(radius: 0.018, height: 0.42)
            post.materials = [painted(UIColor(white: 0.25, alpha: 1), roughness: 0.5)]
            let node = SCNNode(geometry: post)
            node.position = SCNVector3(x, 0.72, 1.42)
            root.addChildNode(node)
        }

        let light = SCNLight()
        light.type = .omni
        light.color = UIColor(red: 1, green: 0.75, blue: 0.4, alpha: 1)
        light.intensity = 0
        light.attenuationEndDistance = 2.0
        let lightNode = SCNNode()
        lightNode.light = light
        lightNode.position = SCNVector3(-2.15, 0.7, 1.15)
        lightNode.name = "nightLamp"
        root.addChildNode(lightNode)
    }

    private static func addHills(to root: SCNNode) {
        let ridge = UIColor(red: 0.38, green: 0.48, blue: 0.40, alpha: 1)
        let far = UIColor(red: 0.45, green: 0.50, blue: 0.52, alpha: 1)
        let peaks: [(Float, Float, CGFloat, CGFloat, UIColor)] = [
            (-2.6, -3.7, 1.3, 0.55, ridge),
            (-1.1, -3.85, 1.6, 0.72, far),
            (0.6, -3.8, 1.8, 0.85, ridge),
            (2.3, -3.7, 1.4, 0.6, far),
            (3.3, -3.55, 0.9, 0.4, ridge)
        ]
        for peak in peaks {
            let hill = SCNCone(topRadius: 0.02, bottomRadius: peak.2, height: peak.3)
            hill.materials = [painted(peak.4, roughness: 0.9)]
            let node = SCNNode(geometry: hill)
            node.position = SCNVector3(peak.0, Float(peak.3) / 2 + 0.04, peak.1)
            root.addChildNode(node)
        }
    }

    private static func addClouds(to root: SCNNode) {
        let group = SCNNode()
        group.name = cloudsName
        let puffColor = UIColor(white: 0.97, alpha: 0.92)
        let clusters: [(Float, Float, Float, Float)] = [
            (-2.4, 4.6, -1.6, 1.0),
            (1.8, 4.9, 0.2, 1.15),
            (0.4, 4.7, 2.2, 0.9),
            (-0.6, 5.1, -2.8, 0.8)
        ]
        for (i, c) in clusters.enumerated() {
            let cloud = SCNNode()
            cloud.name = "cloud\(i)"
            cloud.position = SCNVector3(c.0, c.1, c.2)
            let puffs: [(Float, Float, Float, CGFloat)] = [
                (0, 0, 0, 0.38), (0.32, -0.04, 0.08, 0.28),
                (-0.3, -0.02, -0.06, 0.26), (0.1, 0.12, -0.1, 0.22)
            ]
            for p in puffs {
                let sphere = SCNSphere(radius: p.3 * CGFloat(c.3))
                sphere.materials = [painted(puffColor, roughness: 0.95)]
                sphere.materials.first?.transparency = 0.92
                let node = SCNNode(geometry: sphere)
                node.position = SCNVector3(p.0, p.1, p.2)
                node.name = "cloudPuff"
                cloud.addChildNode(node)
            }
            group.addChildNode(cloud)
        }
        root.addChildNode(group)
    }

    private static func addRain(to root: SCNNode) {
        let rain = SCNParticleSystem()
        rain.birthRate = 0
        rain.particleLifeSpan = 0.55
        rain.particleLifeSpanVariation = 0.1
        rain.emitterShape = SCNBox(width: 8.2, height: 0.1, length: 8.2, chamferRadius: 0)
        rain.birthLocation = .volume
        rain.emittingDirection = SCNVector3(0.45, -1, 0.1)
        rain.spreadingAngle = 4
        rain.particleVelocity = 6.2
        rain.particleVelocityVariation = 0.8
        rain.particleSize = 0.012
        rain.particleSizeVariation = 0.004
        rain.particleColor = UIColor(red: 0.78, green: 0.86, blue: 0.95, alpha: 0.55)
        rain.stretchFactor = 0.08
        rain.blendMode = .alpha
        rain.isLightingEnabled = false
        let node = SCNNode()
        node.name = rainName
        node.position = SCNVector3(0, 5.4, 0)
        node.addParticleSystem(rain)
        root.addChildNode(node)
    }

    private static func addLights(to root: SCNNode) {
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 400
        ambient.color = UIColor(white: 0.85, alpha: 1)
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        ambientNode.name = ambientName
        root.addChildNode(ambientNode)

        let sun = SCNLight()
        sun.type = .directional
        sun.intensity = 900
        sun.castsShadow = true
        sun.shadowMode = .deferred
        sun.shadowSampleCount = 8
        sun.shadowRadius = 3
        sun.shadowColor = UIColor(white: 0, alpha: 0.45)
        sun.orthographicScale = 10
        sun.automaticallyAdjustsShadowProjection = true
        let sunNode = SCNNode()
        sunNode.light = sun
        sunNode.name = sunName
        sunNode.position = SCNVector3(4, 8, 3)
        sunNode.look(at: SCNVector3Zero)
        root.addChildNode(sunNode)
    }

    static let cameraName = "heroCamera"

    private static func addCamera(to root: SCNNode) {
        let camera = SCNCamera()
        camera.usesOrthographicProjection = true
        camera.orthographicScale = 10.4
        camera.zNear = 0.1
        camera.zFar = 80
        camera.wantsHDR = true
        camera.bloomIntensity = 0.06
        camera.bloomThreshold = 0.92
        let node = SCNNode()
        node.camera = camera
        node.name = cameraName
        node.position = SCNVector3(7.2, 6.4, 7.2)
        node.look(at: SCNVector3(0, 0.6, 0))
        root.addChildNode(node)
    }

    // MARK: - Materials

    static func painted(_ color: UIColor, roughness: CGFloat) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = color
        m.roughness.contents = roughness
        m.metalness.contents = 0.04
        m.lightingModel = .physicallyBased
        m.locksAmbientWithDiffuse = true
        return m
    }

    static func metal(_ color: UIColor) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = color
        m.metalness.contents = 0.88
        m.roughness.contents = 0.22
        m.lightingModel = .physicallyBased
        return m
    }
}

private extension UIColor {
    func darker(_ amount: CGFloat) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return UIColor(red: max(0, r - amount), green: max(0, g - amount), blue: max(0, b - amount), alpha: a)
    }
}
#endif
