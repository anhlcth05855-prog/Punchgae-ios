import SceneKit
import UIKit

public class PunchGloveNode: SCNNode {
    public let skin: GloveSkin
    
    // Geometry parts
    private var baseNode: SCNNode!
    private var armSegments: [SCNNode] = []
    private var gloveHeadNode: SCNNode!
    private var gloveCuffNode: SCNNode!
    private var gloveThumbNode: SCNNode!
    
    // Punch State
    public private(set) var isPunching: Bool = false
    public var restingPosition: SCNVector3 = SCNVector3(0.55, -0.65, -1.2)
    
    public init(skin: GloveSkin) {
        self.skin = skin
        super.init()
        self.name = "punch_glove_system"
        self.position = restingPosition
        
        buildTelescopicGloveSystem()
        setupGlovePhysics()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Procedural Telescopic Glove & Arm Geometry
    private func buildTelescopicGloveSystem() {
        baseNode = SCNNode()
        baseNode.name = "glove_base"
        self.addChildNode(baseNode)
        
        // 1. Telescopic Arm Segments (accordion/concentric cylinders)
        let segmentCount = 6
        let woodMat = SCNMaterial()
        woodMat.diffuse.contents = UIColor(hex: "#FFCC80") // Bamboo/wood rod or metal
        woodMat.roughness.contents = 0.3
        
        for i in 0..<segmentCount {
            let radius = 0.11 - (CGFloat(i) * 0.01)
            let segGeo = SCNCylinder(radius: radius, height: 0.4)
            segGeo.firstMaterial = woodMat
            
            let segNode = SCNNode(geometry: segGeo)
            segNode.eulerAngles = SCNVector3(Float.pi / 2.0, 0, 0)
            segNode.position = SCNVector3(0, 0, -Float(i) * 0.2)
            baseNode.addChildNode(segNode)
            armSegments.append(segNode)
        }
        
        // 2. Glove Head Assembly
        gloveHeadNode = SCNNode()
        gloveHeadNode.name = "boxing_glove_head"
        gloveHeadNode.position = SCNVector3(0, 0, -1.2)
        baseNode.addChildNode(gloveHeadNode)
        
        // Glove Wrist Cuff
        let cuffGeo = SCNCylinder(radius: 0.26, height: 0.35)
        let cuffMat = SCNMaterial()
        cuffMat.diffuse.contents = skin.secondaryUIColor
        cuffGeo.firstMaterial = cuffMat
        gloveCuffNode = SCNNode(geometry: cuffGeo)
        gloveCuffNode.eulerAngles = SCNVector3(Float.pi / 2.0, 0, 0)
        gloveCuffNode.position = SCNVector3(0, 0, 0.15)
        gloveHeadNode.addChildNode(gloveCuffNode)
        
        // Main Boxing Glove Fist (Rounded Box / Bulbous Sphere)
        let fistGeo = SCNSphere(radius: 0.38)
        let gloveMat = SCNMaterial()
        gloveMat.diffuse.contents = skin.primaryUIColor
        gloveMat.roughness.contents = 0.25
        gloveMat.metalness.contents = (skin.style == .golden || skin.style == .cyber) ? 0.85 : 0.05
        fistGeo.firstMaterial = gloveMat
        
        let fistNode = SCNNode(geometry: fistGeo)
        fistNode.scale = SCNVector3(1.1, 1.25, 1.4) // Elongated boxing glove shape
        gloveHeadNode.addChildNode(fistNode)
        
        // Glove Thumb Knuckle
        let thumbGeo = SCNSphere(radius: 0.2)
        thumbGeo.firstMaterial = gloveMat
        gloveThumbNode = SCNNode(geometry: thumbGeo)
        gloveThumbNode.position = SCNVector3(-0.25, 0.05, -0.15)
        gloveHeadNode.addChildNode(gloveThumbNode)
        
        // Skin-specific Custom Decorations
        switch skin.style {
        case .spiked:
            // Add titanium spikes around knuckles
            let spikePositions: [(Float, Float)] = [(-0.15, 0.15), (0.15, 0.15), (-0.15, -0.15), (0.15, -0.15), (0, 0.25)]
            for (sx, sy) in spikePositions {
                let spikeGeo = SCNPyramid(width: 0.12, height: 0.25, length: 0.12)
                spikeGeo.firstMaterial?.diffuse.contents = skin.accentUIColor
                spikeGeo.firstMaterial?.metalness.contents = 0.9
                let spikeNode = SCNNode(geometry: spikeGeo)
                spikeNode.position = SCNVector3(sx, sy, -0.45)
                spikeNode.eulerAngles = SCNVector3(-Float.pi / 2.0, 0, 0)
                gloveHeadNode.addChildNode(spikeNode)
            }
        case .golden:
            // High shine sheen
            gloveMat.emission.contents = UIColor.systemYellow.withAlphaComponent(0.25)
        case .cyber:
            // Neon glowing rings
            let ring = SCNTube(innerRadius: 0.27, outerRadius: 0.31, height: 0.1)
            ring.firstMaterial?.diffuse.contents = skin.accentUIColor
            ring.firstMaterial?.emission.contents = skin.accentUIColor
            let ringNode = SCNNode(geometry: ring)
            ringNode.eulerAngles = SCNVector3(Float.pi / 2.0, 0, 0)
            gloveHeadNode.addChildNode(ringNode)
        case .shark:
            // Cartoon shark eyes & teeth band
            let eye = SCNSphere(radius: 0.08)
            eye.firstMaterial?.diffuse.contents = UIColor.white
            let eyeNode = SCNNode(geometry: eye)
            eyeNode.position = SCNVector3(0.2, 0.25, -0.2)
            gloveHeadNode.addChildNode(eyeNode)
        case .flame:
            // Blazing emission
            gloveMat.emission.contents = UIColor.systemOrange.withAlphaComponent(0.5)
        default:
            break
        }
    }
    
    // MARK: - Physics Setup
    private func setupGlovePhysics() {
        // Glove head collider
        let sphereGeo = SCNSphere(radius: 0.42)
        let shape = SCNPhysicsShape(geometry: sphereGeo, options: nil)
        let body = SCNPhysicsBody(type: .kinematic, shape: shape)
        body.categoryBitMask = CollisionCategory.punchGlove
        body.contactTestBitMask = CollisionCategory.uncle | CollisionCategory.obstacle
        body.collisionBitMask = 0
        gloveHeadNode.physicsBody = body
    }
    
    // MARK: - Aim & Trajectory
    public func updateAim(normalizedScreenX: Float, normalizedScreenY: Float) {
        guard !isPunching else { return }
        // Tilt glove slightly towards crosshair aiming vector
        let targetRotY = -normalizedScreenX * 0.4
        let targetRotX = normalizedScreenY * 0.35
        self.eulerAngles = SCNVector3(targetRotX, targetRotY, 0)
    }
    
    // MARK: - Elastic Telescopic Punch Execution
    public func launchPunch(
        towards targetWorldPosition: SCNVector3,
        speedMultiplier: Float,
        reachMultiplier: Float,
        onImpact: @escaping (SCNVector3) -> Void,
        completion: @escaping () -> Void
    ) {
        guard !isPunching else { return }
        isPunching = true
        
        let startPos = self.position
        let punchDirection = SCNVector3(
            targetWorldPosition.x - startPos.x,
            targetWorldPosition.y - startPos.y,
            targetWorldPosition.z - startPos.z
        )
        let distance = sqrt(punchDirection.x * punchDirection.x + punchDirection.y * punchDirection.y + punchDirection.z * punchDirection.z)
        
        // Orient entire arm towards target
        self.look(at: targetWorldPosition, up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 0, -1))
        
        // Max extension reach
        let maxReach: Float = min(distance, 9.5 * reachMultiplier)
        let launchDuration = Double(max(0.12 / speedMultiplier, 0.07))
        let retractDuration = Double(0.22)
        
        // Extend glove head forward
        let extendGlove = SCNAction.move(to: SCNVector3(0, 0, -maxReach), duration: launchDuration)
        extendGlove.timingMode = .easeInEaseOut
        
        // Extend arm segments proportionally
        for (index, seg) in armSegments.enumerated() {
            let segDist = (maxReach / Float(armSegments.count)) * Float(index + 1)
            let extendSeg = SCNAction.move(to: SCNVector3(0, 0, -segDist), duration: launchDuration)
            seg.runAction(extendSeg)
        }
        
        // Retract glove head back with elastic spring recoil
        let retractGlove = SCNAction.move(to: SCNVector3(0, 0, -1.2), duration: retractDuration)
        retractGlove.timingMode = .easeOut
        
        // Spring overshoot bounce
        let bounceForward = SCNAction.move(to: SCNVector3(0, 0, -1.35), duration: 0.06)
        let bounceSettle = SCNAction.move(to: SCNVector3(0, 0, -1.2), duration: 0.06)
        
        let gloveSequence = SCNAction.sequence([
            extendGlove,
            SCNAction.run { [weak self] _ in
                guard let self = self else { return }
                onImpact(self.gloveHeadNode.presentation.worldPosition)
            },
            retractGlove,
            bounceForward,
            bounceSettle,
            SCNAction.run { [weak self] _ in
                guard let self = self else { return }
                self.isPunching = false
                self.eulerAngles = SCNVector3Zero
                completion()
            }
        ])
        
        gloveHeadNode.runAction(gloveSequence)
        
        // Retract arm segments back
        for (index, seg) in armSegments.enumerated() {
            let originalDist = Float(index) * 0.2
            let retractSeg = SCNAction.sequence([
                SCNAction.wait(duration: launchDuration),
                SCNAction.move(to: SCNVector3(0, 0, -originalDist), duration: retractDuration)
            ])
            seg.runAction(retractSeg)
        }
    }
}
