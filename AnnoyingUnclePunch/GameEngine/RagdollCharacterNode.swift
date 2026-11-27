import SceneKit
import UIKit

public enum UncleState {
    case active
    case knockedOut
}

public class RagdollCharacterNode: SCNNode {
    public let config: UncleSpawnConfig
    public private(set) var currentState: UncleState = .active
    public private(set) var currentHealth: Int
    
    // Node references for procedural animation & facial expressions
    public private(set) var headNode: SCNNode!
    public private(set) var torsoNode: SCNNode!
    public private(set) var leftArmNode: SCNNode!
    public private(set) var rightArmNode: SCNNode!
    public private(set) var leftLegNode: SCNNode!
    public private(set) var rightLegNode: SCNNode!
    public private(set) var leftEyeNode: SCNNode!
    public private(set) var rightEyeNode: SCNNode!
    public private(set) var mouthNode: SCNNode!
    
    public init(config: UncleSpawnConfig) {
        self.config = config
        self.currentHealth = config.health
        super.init()
        self.name = "uncle_\(config.id)"
        self.position = config.scnPosition
        self.eulerAngles = SCNVector3(0, config.rotationY * .pi / 180.0, 0)
        self.scale = SCNVector3(config.scale, config.scale, config.scale)
        
        buildCartoonCharacterGeometry()
        setupPhysicsBody()
        startIdleTauntAnimation()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Procedural Cartoon Geometry Construction
    private func buildCartoonCharacterGeometry() {
        let skinColor = UIColor(hex: config.variant.skinHex)
        let headColor = UIColor(hex: config.variant.headHex)
        let hairColor = UIColor(hex: config.variant.hairHex)
        
        // 1. Torso
        let torsoGeo = SCNCapsule(capRadius: 0.36, height: 1.05)
        torsoGeo.firstMaterial?.diffuse.contents = skinColor
        torsoGeo.firstMaterial?.roughness.contents = 0.5
        torsoNode = SCNNode(geometry: torsoGeo)
        torsoNode.position = SCNVector3(0, 1.05, 0)
        torsoNode.name = "torso"
        self.addChildNode(torsoNode)
        
        // 2. Head
        let headGeo = SCNSphere(radius: 0.40)
        headGeo.firstMaterial?.diffuse.contents = headColor
        headNode = SCNNode(geometry: headGeo)
        headNode.position = SCNVector3(0, 0.70, 0)
        headNode.name = "head"
        torsoNode.addChildNode(headNode)
        
        // Reddish-Brown Fringe Hair (Matching the game video)
        for side in [-1.0, 1.0] {
            let sideHairGeo = SCNCylinder(radius: 0.12, height: 0.35)
            sideHairGeo.firstMaterial?.diffuse.contents = hairColor
            let sideHairNode = SCNNode(geometry: sideHairGeo)
            sideHairNode.position = SCNVector3(Float(side) * 0.34, 0.12, -0.05)
            sideHairNode.eulerAngles = SCNVector3(0, 0, Float(side) * -0.3)
            headNode.addChildNode(sideHairNode)
        }
        // Top hair tuft
        let topHairGeo = SCNSphere(radius: 0.16)
        topHairGeo.firstMaterial?.diffuse.contents = hairColor
        let topHairNode = SCNNode(geometry: topHairGeo)
        topHairNode.position = SCNVector3(0, 0.38, -0.05)
        headNode.addChildNode(topHairNode)
        
        // Big cartoon eyes
        for side in [-1.0, 1.0] {
            let eyeWhiteGeo = SCNSphere(radius: 0.13)
            eyeWhiteGeo.firstMaterial?.diffuse.contents = UIColor.white
            let eyeNode = SCNNode(geometry: eyeWhiteGeo)
            eyeNode.position = SCNVector3(Float(side) * 0.17, 0.10, 0.33)
            
            let pupilGeo = SCNSphere(radius: 0.055)
            pupilGeo.firstMaterial?.diffuse.contents = UIColor.black
            let pupilNode = SCNNode(geometry: pupilGeo)
            pupilNode.position = SCNVector3(0, 0, 0.09)
            eyeNode.addChildNode(pupilNode)
            
            headNode.addChildNode(eyeNode)
            if side < 0 { leftEyeNode = eyeNode } else { rightEyeNode = eyeNode }
        }
        
        // Button nose
        let noseGeo = SCNSphere(radius: 0.08)
        noseGeo.firstMaterial?.diffuse.contents = UIColor.black
        let noseNode = SCNNode(geometry: noseGeo)
        noseNode.position = SCNVector3(0, -0.02, 0.40)
        headNode.addChildNode(noseNode)
        
        // Goofy open smile
        let mouthGeo = SCNCapsule(capRadius: 0.07, height: 0.25)
        mouthGeo.firstMaterial?.diffuse.contents = UIColor(hex: "#B71C1C")
        mouthNode = SCNNode(geometry: mouthGeo)
        mouthNode.position = SCNVector3(0, -0.18, 0.33)
        mouthNode.eulerAngles = SCNVector3(0, 0, Float.pi / 2.0)
        headNode.addChildNode(mouthNode)
        
        // 3. Left Arm
        let leftArmGeo = SCNCapsule(capRadius: 0.11, height: 0.70)
        leftArmGeo.firstMaterial?.diffuse.contents = skinColor
        leftArmNode = SCNNode(geometry: leftArmGeo)
        leftArmNode.position = SCNVector3(-0.46, 0.2, 0)
        leftArmNode.eulerAngles = SCNVector3(0, 0, 0.25)
        torsoNode.addChildNode(leftArmNode)
        
        // 4. Right Arm
        let rightArmGeo = SCNCapsule(capRadius: 0.11, height: 0.70)
        rightArmGeo.firstMaterial?.diffuse.contents = skinColor
        rightArmNode = SCNNode(geometry: rightArmGeo)
        rightArmNode.position = SCNVector3(0.46, 0.2, 0)
        rightArmNode.eulerAngles = SCNVector3(0, 0, -0.25)
        torsoNode.addChildNode(rightArmNode)
        
        // 5. Left Leg
        let leftLegGeo = SCNCapsule(capRadius: 0.12, height: 0.70)
        leftLegGeo.firstMaterial?.diffuse.contents = skinColor
        leftLegNode = SCNNode(geometry: leftLegGeo)
        leftLegNode.position = SCNVector3(-0.20, -0.65, 0)
        torsoNode.addChildNode(leftLegNode)
        
        // 6. Right Leg
        let rightLegGeo = SCNCapsule(capRadius: 0.12, height: 0.70)
        rightLegGeo.firstMaterial?.diffuse.contents = skinColor
        rightLegNode = SCNNode(geometry: rightLegGeo)
        rightLegNode.position = SCNVector3(0.20, -0.65, 0)
        torsoNode.addChildNode(rightLegNode)
        
        // Sitting pose adjustment
        if config.role == .sittingOnStool {
            leftLegNode.eulerAngles = SCNVector3(-Float.pi / 2.2, 0, 0)
            rightLegNode.eulerAngles = SCNVector3(-Float.pi / 2.2, 0, 0)
            torsoNode.position = SCNVector3(0, 0.75, 0)
        }
    }
    
    // MARK: - Physics Setup
    private func setupPhysicsBody() {
        let bodyShape = SCNPhysicsShape(node: torsoNode, options: [
            SCNPhysicsShape.Option.type: SCNPhysicsShape.ShapeType.convexHull
        ])
        let physics = SCNPhysicsBody(type: .kinematic, shape: bodyShape)
        physics.categoryBitMask = CollisionCategory.uncle
        physics.contactTestBitMask = CollisionCategory.punchGlove | CollisionCategory.obstacle
        physics.collisionBitMask = CollisionCategory.punchGlove | CollisionCategory.obstacle | CollisionCategory.environment
        self.physicsBody = physics
    }
    
    // MARK: - Taunting & Idle Animations
    private func startIdleTauntAnimation() {
        switch config.role {
        case .standardIdle:
            // Crossed hands / coy taunting pose like Level 1 in video
            let wiggleLeft = SCNAction.rotateBy(x: 0, y: 0.15, z: 0.08, duration: 0.5)
            let wiggleRight = SCNAction.rotateBy(x: 0, y: -0.3, z: -0.16, duration: 1.0)
            let returnMid = SCNAction.rotateBy(x: 0, y: 0.15, z: 0.08, duration: 0.5)
            torsoNode.runAction(SCNAction.repeatForever(SCNAction.sequence([wiggleLeft, wiggleRight, returnMid])))
            
        case .tauntingDance, .standingOnTable:
            // Hands on hips dancing (as seen in video Level 4)
            leftArmNode.eulerAngles = SCNVector3(0, 0, 1.2)
            rightArmNode.eulerAngles = SCNVector3(0, 0, -1.2)
            
            let hipDance1 = SCNAction.rotateBy(x: 0, y: 0.35, z: 0.2, duration: 0.3)
            let hipDance2 = SCNAction.rotateBy(x: 0, y: -0.7, z: -0.4, duration: 0.6)
            let hipDance3 = SCNAction.rotateBy(x: 0, y: 0.35, z: 0.2, duration: 0.3)
            torsoNode.runAction(SCNAction.repeatForever(SCNAction.sequence([hipDance1, hipDance2, hipDance3])))
            
        case .sittingOnStool:
            // Head bob while sitting
            let headBob = SCNAction.sequence([
                SCNAction.rotateBy(x: 0.1, y: 0.1, z: 0, duration: 0.4),
                SCNAction.rotateBy(x: -0.2, y: -0.2, z: 0, duration: 0.8),
                SCNAction.rotateBy(x: 0.1, y: 0.1, z: 0, duration: 0.4)
            ])
            headNode.runAction(SCNAction.repeatForever(headBob))
            
        case .balancingOnPole:
            let sway = SCNAction.sequence([
                SCNAction.rotateBy(x: 0.08, y: 0, z: 0.12, duration: 0.6),
                SCNAction.rotateBy(x: -0.16, y: 0, z: -0.24, duration: 1.2),
                SCNAction.rotateBy(x: 0.08, y: 0, z: 0.12, duration: 0.6)
            ])
            self.runAction(SCNAction.repeatForever(sway))
            
        case .doghousePeekaboo:
            let peekOut = SCNAction.moveBy(x: 0, y: 0, z: 0.9, duration: 0.6)
            peekOut.timingMode = .easeOut
            let stay = SCNAction.wait(duration: 1.0)
            let hide = SCNAction.moveBy(x: 0, y: 0, z: -0.9, duration: 0.4)
            hide.timingMode = .easeIn
            let waitHidden = SCNAction.wait(duration: 0.8)
            self.runAction(SCNAction.repeatForever(SCNAction.sequence([peekOut, stay, hide, waitHidden])))
            
        case .swivelChairBoss:
            let spin = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 0.4, z: 0, duration: 1.5)
            let spinBack = SCNAction.rotateBy(x: 0, y: -CGFloat.pi * 0.4, z: 0, duration: 1.5)
            self.runAction(SCNAction.repeatForever(SCNAction.sequence([spin, spinBack])))
            
        case .swingTrapeze:
            let swingLeft = SCNAction.moveBy(x: -2.0, y: 0.4, z: 0, duration: 0.9)
            swingLeft.timingMode = .easeInEaseOut
            let swingRight = SCNAction.moveBy(x: 4.0, y: 0.0, z: 0, duration: 1.8)
            swingRight.timingMode = .easeInEaseOut
            let returnSwing = SCNAction.moveBy(x: -2.0, y: -0.4, z: 0, duration: 0.9)
            returnSwing.timingMode = .easeInEaseOut
            self.runAction(SCNAction.repeatForever(SCNAction.sequence([swingLeft, swingRight, returnSwing])))
            
        case .fastRunner:
            let runLeft = SCNAction.moveBy(x: -2.5, y: 0, z: 0, duration: 1.1)
            let flip = SCNAction.rotateBy(x: 0, y: CGFloat.pi, z: 0, duration: 0.1)
            let runRight = SCNAction.moveBy(x: 2.5, y: 0, z: 0, duration: 1.1)
            self.runAction(SCNAction.repeatForever(SCNAction.sequence([runLeft, flip, runRight, flip])))
            
        case .giantBoss, .humanPyramidBase, .humanPyramidTop:
            let slightBreathing = SCNAction.sequence([
                SCNAction.scale(to: CGFloat(config.scale * 1.04), duration: 0.6),
                SCNAction.scale(to: CGFloat(config.scale), duration: 0.6)
            ])
            self.runAction(SCNAction.repeatForever(slightBreathing))
        }
    }
    
    // MARK: - Hit & Ragdoll Reaction
    public func takeHit(punchDirection: SCNVector3, forceMultiplier: Float) {
        guard currentState == .active else { return }
        
        currentHealth -= 1
        
        self.removeAllActions()
        torsoNode.removeAllActions()
        headNode.removeAllActions()
        rightArmNode.removeAllActions()
        leftArmNode.removeAllActions()
        
        leftEyeNode.runAction(SCNAction.scale(to: 2.2, duration: 0.1))
        rightEyeNode.runAction(SCNAction.scale(to: 2.2, duration: 0.1))
        
        mouthNode.geometry?.firstMaterial?.diffuse.contents = UIColor.black
        mouthNode.scale = SCNVector3(1.8, 1.8, 1.8)
        
        if currentHealth <= 0 {
            currentState = .knockedOut
            
            ParticleEffects.attachDizzyStars(to: headNode)
            
            let dynamicBody = SCNPhysicsBody(type: .dynamic, shape: nil)
            dynamicBody.mass = 22.0
            dynamicBody.friction = 0.5
            dynamicBody.restitution = 0.4
            dynamicBody.angularDamping = 0.15
            dynamicBody.categoryBitMask = CollisionCategory.uncle
            dynamicBody.collisionBitMask = CollisionCategory.environment | CollisionCategory.obstacle
            self.physicsBody = dynamicBody
            
            let baseForce: Float = 140.0 * forceMultiplier
            let launchImpulse = SCNVector3(
                punchDirection.x * baseForce + Float.random(in: -15...15),
                max(punchDirection.y * baseForce, 45.0) + Float.random(in: 25...65),
                punchDirection.z * baseForce
            )
            
            let torque = SCNVector4(
                Float.random(in: -1...1),
                Float.random(in: -1...1),
                Float.random(in: -1...1),
                Float.random(in: 15...35)
            )
            
            self.physicsBody?.applyForce(launchImpulse, asImpulse: true)
            self.physicsBody?.applyTorque(torque, asImpulse: true)
            
            let flailArmL = SCNAction.rotateBy(x: 3.5, y: 1.2, z: 2.0, duration: 0.5)
            let flailArmR = SCNAction.rotateBy(x: -3.5, y: -1.2, z: -2.0, duration: 0.5)
            leftArmNode.runAction(flailArmL)
            rightArmNode.runAction(flailArmR)
            
        } else {
            let flinch = SCNAction.sequence([
                SCNAction.moveBy(x: CGFloat(punchDirection.x * 0.4), y: 0.2, z: CGFloat(punchDirection.z * 0.4), duration: 0.1),
                SCNAction.moveBy(x: CGFloat(-punchDirection.x * 0.4), y: -0.2, z: CGFloat(-punchDirection.z * 0.4), duration: 0.2)
            ])
            self.runAction(flinch)
        }
    }
}
