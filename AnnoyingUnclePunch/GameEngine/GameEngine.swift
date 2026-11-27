import SceneKit
import UIKit
import Combine

public class GameEngine: NSObject, SCNPhysicsContactDelegate {
    public static let shared = GameEngine()
    
    // Scene & View
    public let scene = SCNScene()
    public weak var sceneView: SCNView?
    
    // Core Nodes
    public private(set) var cameraNode: SCNNode!
    public private(set) var punchGlove: PunchGloveNode!
    public private(set) var activeUncles: [RagdollCharacterNode] = []
    public private(set) var activeObstacles: [SCNNode] = []
    
    // Game loop & state
    private var isEngineReady = false
    private var lastPunchTime: TimeInterval = 0
    private var cancellables = Set<AnyCancellable>()
    
    public override init() {
        super.init()
        setupSceneLightingAndCamera()
        setupPhysicsWorld()
        setupPunchGlove()
        observeGameState()
    }
    
    // MARK: - Scene Lighting & Camera Setup
    private func setupSceneLightingAndCamera() {
        cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.fieldOfView = 58.0
        cameraNode.camera?.zNear = 0.1
        cameraNode.camera?.zFar = 60.0
        cameraNode.position = SCNVector3(0, 1.45, 0.0)
        scene.rootNode.addChildNode(cameraNode)
        
        let sunNode = SCNNode()
        sunNode.light = SCNLight()
        sunNode.light?.type = .directional
        sunNode.light?.color = UIColor(white: 1.0, alpha: 1.0)
        sunNode.light?.castsShadow = true
        sunNode.light?.shadowMode = .deferred
        sunNode.light?.shadowSampleCount = 4
        sunNode.light?.shadowColor = UIColor.black.withAlphaComponent(0.35)
        sunNode.position = SCNVector3(5, 12, 6)
        sunNode.look(at: SCNVector3(0, 1, -5), up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 0, -1))
        scene.rootNode.addChildNode(sunNode)
        
        let ambientNode = SCNNode()
        ambientNode.light = SCNLight()
        ambientNode.light?.type = .ambient
        ambientNode.light?.color = UIColor(white: 0.65, alpha: 1.0)
        scene.rootNode.addChildNode(ambientNode)
    }
    
    // MARK: - Physics World Setup
    private func setupPhysicsWorld() {
        scene.physicsWorld.contactDelegate = self
        scene.physicsWorld.gravity = SCNVector3(0, -9.8, 0)
        scene.physicsWorld.speed = 1.0
    }
    
    // MARK: - Punch Glove System
    public func setupPunchGlove() {
        punchGlove?.removeFromParentNode()
        
        let skin = GameState.shared.selectedSkin
        punchGlove = PunchGloveNode(skin: skin)
        cameraNode.addChildNode(punchGlove)
    }
    
    // MARK: - Level Loading
    public func loadActiveLevel() {
        let level = GameState.shared.activeLevelData
        let (uncles, obstacles) = LevelBuilder.buildLevelEnvironment(level: level, in: scene)
        self.activeUncles = uncles
        self.activeObstacles = obstacles
        self.isEngineReady = true
        scene.physicsWorld.speed = 1.0
    }
    
    private func observeGameState() {
        GameState.shared.$selectedGloveId
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.setupPunchGlove()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Touch Interaction & Aiming
    public func updateAim(normalizedX: Float, normalizedY: Float) {
        punchGlove.updateAim(normalizedScreenX: normalizedX, normalizedScreenY: normalizedY)
    }
    
    public func throwPunch(at screenPoint: CGPoint, viewSize: CGSize) {
        guard isEngineReady, !punchGlove.isPunching else { return }
        
        let now = Date().timeIntervalSince1970
        guard now - lastPunchTime > 0.18 else { return }
        lastPunchTime = now
        
        let targetWorldPos = projectScreenToTarget(point: screenPoint, in: viewSize)
        
        // Audio & Haptic feedback on launch
        SoundManager.shared.playPunchLaunch()
        SoundManager.shared.playSpringStretch()
        HapticFeedbackManager.shared.punchLaunch()
        
        // Spawn Air Speed Lines (as seen in video frame 04)
        let gloveWorldPos = punchGlove.presentation.worldPosition
        ParticleEffects.spawnWindStreaks(along: gloveWorldPos, to: targetWorldPos, in: scene)
        
        let speed = GameState.shared.effectiveSpeedMultiplier
        let reach = GameState.shared.effectiveReachMultiplier
        
        punchGlove.launchPunch(
            towards: targetWorldPos,
            speedMultiplier: speed,
            reachMultiplier: reach,
            onImpact: { [weak self] impactWorldPos in
                self?.checkProximityHits(at: impactWorldPos)
            },
            completion: {
            }
        )
    }
    
    private func projectScreenToTarget(point: CGPoint, in viewSize: CGSize) -> SCNVector3 {
        guard let view = sceneView else {
            let normX = Float((point.x / viewSize.width) * 2.0 - 1.0)
            let normY = Float(1.0 - (point.y / viewSize.height) * 2.0)
            return SCNVector3(normX * 3.5, 1.2 + (normY * 2.5), -6.0)
        }
        
        let hitResults = view.hitTest(point, options: [
            SCNHitTestOption.categoryBitMask: CollisionCategory.uncle | CollisionCategory.obstacle | CollisionCategory.environment,
            SCNHitTestOption.searchMode: SCNHitTestSearchMode.closest.rawValue
        ])
        
        if let firstHit = hitResults.first {
            return firstHit.worldCoordinates
        } else {
            let near = view.unprojectPoint(SCNVector3(Float(point.x), Float(point.y), 0.0))
            let far = view.unprojectPoint(SCNVector3(Float(point.x), Float(point.y), 1.0))
            let dir = SCNVector3(far.x - near.x, far.y - near.y, far.z - near.z)
            let targetZ: Float = -6.0
            let t = (targetZ - near.z) / dir.z
            return SCNVector3(near.x + dir.x * t, near.y + dir.y * t, targetZ)
        }
    }
    
    private func checkProximityHits(at impactPos: SCNVector3) {
        let hitRadius: Float = 1.3
        
        for uncle in activeUncles where uncle.currentState == .active {
            let unclePos = uncle.presentation.worldPosition
            let dx = unclePos.x - impactPos.x
            let dy = unclePos.y - impactPos.y
            let dz = unclePos.z - impactPos.z
            let dist = sqrt(dx*dx + dy*dy + dz*dz)
            
            if dist < hitRadius {
                hitUncle(uncle, hitPosition: impactPos)
                return
            }
        }
        
        for obstacle in activeObstacles where obstacle.name == "tnt_barrel" {
            let obsPos = obstacle.presentation.worldPosition
            let dx = obsPos.x - impactPos.x
            let dy = obsPos.y - impactPos.y
            let dz = obsPos.z - impactPos.z
            let dist = sqrt(dx*dx + dy*dy + dz*dz)
            
            if dist < 1.4 {
                detonateTNT(barrel: obstacle)
                return
            }
        }
    }
    
    // MARK: - Contact Delegate (Direct Collision)
    public func physicsWorld(_ world: SCNPhysicsWorld, didBegin contact: SCNPhysicsContact) {
        let maskA = contact.nodeA.physicsBody?.categoryBitMask ?? 0
        let maskB = contact.nodeB.physicsBody?.categoryBitMask ?? 0
        
        if (maskA == CollisionCategory.punchGlove && maskB == CollisionCategory.uncle) {
            handleGloveHit(contact: contact, uncleNode: contact.nodeB)
        } else if (maskB == CollisionCategory.punchGlove && maskA == CollisionCategory.uncle) {
            handleGloveHit(contact: contact, uncleNode: contact.nodeA)
        }
        
        if (maskA == CollisionCategory.punchGlove && maskB == CollisionCategory.obstacle) {
            if contact.nodeB.name == "tnt_barrel" {
                detonateTNT(barrel: contact.nodeB)
            }
        } else if (maskB == CollisionCategory.punchGlove && maskA == CollisionCategory.obstacle) {
            if contact.nodeA.name == "tnt_barrel" {
                detonateTNT(barrel: contact.nodeA)
            }
        }
    }
    
    private func handleGloveHit(contact: SCNPhysicsContact, uncleNode: SCNNode) {
        guard let uncle = findUncleAncestor(for: uncleNode), uncle.currentState == .active else { return }
        hitUncle(uncle, hitPosition: contact.contactPoint)
    }
    
    private func findUncleAncestor(for node: SCNNode) -> RagdollCharacterNode? {
        var curr: SCNNode? = node
        while let c = curr {
            if let uncle = c as? RagdollCharacterNode {
                return uncle
            }
            curr = c.parent
        }
        return nil
    }
    
    // MARK: - Hit Resolution & Slow-Mo K.O.
    private func hitUncle(_ uncle: RagdollCharacterNode, hitPosition: SCNVector3) {
        guard uncle.currentState == .active else { return }
        
        let punchDir = SCNVector3(0, 0.45, -1.0)
        let force = GameState.shared.effectiveForceMultiplier
        
        uncle.takeHit(punchDirection: punchDir, forceMultiplier: force)
        
        SoundManager.shared.playPunchImpact()
        SoundManager.shared.playUncleGrunt()
        HapticFeedbackManager.shared.punchImpact(strength: force)
        
        // Spawn Debris & Stars (as seen in video frame 02)
        ParticleEffects.spawnDebrisChunks(at: hitPosition, in: scene)
        ParticleEffects.spawnHitSparkles(at: hitPosition, in: scene)
        ParticleEffects.shakeCamera(cameraNode: cameraNode, intensity: 0.35)
        
        DispatchQueue.main.async {
            GameState.shared.recordUncleKnockout()
            
            let cheer = GameState.shared.lastKnockoutMessage ?? "WHAM!"
            ParticleEffects.spawnComicText(text: cheer, at: hitPosition, in: self.scene)
            
            let remaining = self.activeUncles.filter { $0.currentState == .active }.count
            if remaining == 0 {
                self.triggerVictoryCelebration(at: hitPosition)
            }
        }
    }
    
    // MARK: - TNT Detonation
    private func detonateTNT(barrel: SCNNode) {
        let barrelPos = barrel.presentation.worldPosition
        
        SoundManager.shared.playExplosion()
        HapticFeedbackManager.shared.explosionImpact()
        ParticleEffects.shakeCamera(cameraNode: cameraNode, intensity: 0.6)
        ParticleEffects.spawnDebrisChunks(at: barrelPos, in: scene)
        ParticleEffects.spawnHitSparkles(at: barrelPos, in: scene)
        ParticleEffects.spawnComicText(text: "KABOOM!", at: barrelPos, in: scene)
        
        barrel.removeFromParentNode()
        
        for uncle in activeUncles where uncle.currentState == .active {
            let blastDir = SCNVector3(
                Float.random(in: -1.0...1.0),
                Float.random(in: 1.0...2.0),
                Float.random(in: -1.5...(-0.5))
            )
            uncle.takeHit(punchDirection: blastDir, forceMultiplier: 2.5)
            
            DispatchQueue.main.async {
                GameState.shared.recordUncleKnockout()
            }
        }
    }
    
    // MARK: - Victory Celebration
    private func triggerVictoryCelebration(at lastPos: SCNVector3) {
        scene.physicsWorld.speed = 0.3
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self = self else { return }
            self.scene.physicsWorld.speed = 1.0
            
            ParticleEffects.spawnConfetti(at: lastPos, in: self.scene)
            SoundManager.shared.playWinFanfare()
            HapticFeedbackManager.shared.levelSuccess()
        }
    }
}
