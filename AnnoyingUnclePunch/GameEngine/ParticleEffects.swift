import SceneKit
import UIKit

public struct CollisionCategory {
    public static let punchGlove: Int   = 1 << 0
    public static let uncle: Int        = 1 << 1
    public static let obstacle: Int     = 1 << 2
    public static let environment: Int  = 1 << 3
    public static let debris: Int       = 1 << 4
}

public class ParticleEffects {
    
    // MARK: - 3D Comic Text Billboard ("WHAM!", "POW!", "K.O.!")
    public static func spawnComicText(text: String, at position: SCNVector3, in scene: SCNScene) {
        let textNode = SCNNode()
        
        let scnText = SCNText(string: text, extrusionDepth: 0.25)
        scnText.font = UIFont.systemFont(ofSize: 1.4, weight: .black)
        scnText.alignmentMode = CATextLayerAlignmentMode.center.rawValue
        
        let material = SCNMaterial()
        let colors: [UIColor] = [.systemYellow, .systemRed, .systemOrange, .white]
        material.diffuse.contents = colors.randomElement() ?? .systemYellow
        material.emission.contents = UIColor.systemYellow.withAlphaComponent(0.4)
        scnText.firstMaterial = material
        
        // Center text pivot
        let (minVec, maxVec) = scnText.boundingBox
        let width = maxVec.x - minVec.x
        let height = maxVec.y - minVec.y
        textNode.pivot = SCNMatrix4MakeTranslation(minVec.x + width / 2.0, minVec.y + height / 2.0, 0)
        
        textNode.geometry = scnText
        textNode.position = SCNVector3(position.x, position.y + 1.2, position.z)
        textNode.scale = SCNVector3(0.01, 0.01, 0.01)
        
        // Always face camera
        let billboardConstraint = SCNBillboardConstraint()
        billboardConstraint.freeAxes = .all
        textNode.constraints = [billboardConstraint]
        
        scene.rootNode.addChildNode(textNode)
        
        // Pop-up bounce animation
        let scaleUp = SCNAction.scale(to: 0.65, duration: 0.12)
        scaleUp.timingMode = .easeOut
        let punchScale = SCNAction.scale(to: 0.55, duration: 0.08)
        let floatUp = SCNAction.move(by: SCNVector3(0, 0.8, 0), duration: 0.5)
        let fadeOut = SCNAction.fadeOut(duration: 0.25)
        let remove = SCNAction.removeFromParentNode()
        
        let sequence = SCNAction.sequence([
            scaleUp,
            punchScale,
            SCNAction.group([floatUp, SCNAction.sequence([SCNAction.wait(duration: 0.3), fadeOut])]),
            remove
        ])
        textNode.runAction(sequence)
    }
    
    // MARK: - Impact Debris Chunks (As seen in video frame 02)
    public static func spawnDebrisChunks(at position: SCNVector3, in scene: SCNScene) {
        let chunkCount = 14
        let colors: [UIColor] = [UIColor(hex: "#5D4037"), UIColor(hex: "#795548"), UIColor(hex: "#4E342E"), UIColor.darkGray]
        
        for _ in 0..<chunkCount {
            let chunkNode = SCNNode()
            let size = CGFloat.random(in: 0.12...0.25)
            let box = SCNBox(width: size, height: size * 0.8, length: size, chamferRadius: 0.02)
            box.firstMaterial?.diffuse.contents = colors.randomElement() ?? .darkGray
            chunkNode.geometry = box
            chunkNode.position = position
            
            // Dynamic physics body for debris so it bounces on the floor!
            let shape = SCNPhysicsShape(geometry: box, options: nil)
            let body = SCNPhysicsBody(type: .dynamic, shape: shape)
            body.mass = 1.0
            body.restitution = 0.5
            body.friction = 0.6
            body.categoryBitMask = CollisionCategory.debris
            body.collisionBitMask = CollisionCategory.environment
            chunkNode.physicsBody = body
            
            scene.rootNode.addChildNode(chunkNode)
            
            // Random impulse
            let impulse = SCNVector3(
                Float.random(in: -4.0...4.0),
                Float.random(in: 3.5...7.5),
                Float.random(in: -3.5...2.0)
            )
            body.applyForce(impulse, asImpulse: true)
            
            // Fade and remove after 2.5s
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                chunkNode.runAction(SCNAction.sequence([
                    SCNAction.fadeOut(duration: 0.5),
                    SCNAction.removeFromParentNode()
                ]))
            }
        }
    }
    
    // MARK: - Wind Speed Lines / Air Streaks (As seen in video frame 04)
    public static func spawnWindStreaks(along startPos: SCNVector3, to endPos: SCNVector3, in scene: SCNScene) {
        let streakCount = 8
        for _ in 0..<streakCount {
            let streakNode = SCNNode()
            let length = CGFloat.random(in: 0.6...1.2)
            let plane = SCNPlane(width: 0.08, height: length)
            plane.firstMaterial?.diffuse.contents = UIColor.white.withAlphaComponent(0.8)
            plane.firstMaterial?.isDoubleSided = true
            streakNode.geometry = plane
            
            let t = Float.random(in: 0.2...0.8)
            let midX = startPos.x + (endPos.x - startPos.x) * t + Float.random(in: -0.6...0.6)
            let midY = startPos.y + (endPos.y - startPos.y) * t + Float.random(in: -0.6...0.6)
            let midZ = startPos.z + (endPos.z - startPos.z) * t
            
            streakNode.position = SCNVector3(midX, midY, midZ)
            streakNode.eulerAngles = SCNVector3(Float.random(in: -0.3...0.3), Float.random(in: -0.3...0.3), Float.pi / 2.0)
            
            scene.rootNode.addChildNode(streakNode)
            
            streakNode.runAction(SCNAction.sequence([
                SCNAction.moveBy(x: 0, y: 0, z: -1.5, duration: 0.2),
                SCNAction.fadeOut(duration: 0.1),
                SCNAction.removeFromParentNode()
            ]))
        }
    }
    
    // MARK: - Hit Impact Stars / Sparkles
    public static func spawnHitSparkles(at position: SCNVector3, in scene: SCNScene) {
        let count = 8
        for i in 0..<count {
            let starNode = SCNNode()
            let starGeo = SCNPyramid(width: 0.2, length: 0.2, height: 0.2)
            starGeo.firstMaterial?.diffuse.contents = (i % 2 == 0) ? UIColor.systemYellow : UIColor.systemOrange
            starGeo.firstMaterial?.emission.contents = UIColor.systemYellow
            starNode.geometry = starGeo
            starNode.position = position
            
            scene.rootNode.addChildNode(starNode)
            
            let angle = (Float(i) / Float(count)) * Float.pi * 2.0
            let speed: Float = Float.random(in: 1.8...3.2)
            let dirX = cos(angle) * speed
            let dirY = sin(angle) * speed + Float.random(in: 0.5...1.5)
            let dirZ = Float.random(in: -1.0...1.0)
            
            let flyAction = SCNAction.move(by: SCNVector3(dirX, dirY, dirZ), duration: 0.45)
            flyAction.timingMode = .easeOut
            let rotate = SCNAction.rotateBy(x: 4, y: 4, z: 4, duration: 0.45)
            let shrink = SCNAction.scale(to: 0.01, duration: 0.45)
            let remove = SCNAction.removeFromParentNode()
            
            starNode.runAction(SCNAction.sequence([
                SCNAction.group([flyAction, rotate, shrink]),
                remove
            ]))
        }
    }
    
    // MARK: - Dizzy Circling Stars Around Head
    public static func attachDizzyStars(to headNode: SCNNode) {
        let containerNode = SCNNode()
        containerNode.name = "dizzy_stars_container"
        containerNode.position = SCNVector3(0, 0.8, 0)
        
        let starCount = 4
        let radius: Float = 0.55
        
        for i in 0..<starCount {
            let angle = (Float(i) / Float(starCount)) * Float.pi * 2.0
            let starNode = SCNNode()
            let sphere = SCNSphere(radius: 0.08)
            sphere.firstMaterial?.diffuse.contents = UIColor.systemYellow
            sphere.firstMaterial?.emission.contents = UIColor.systemYellow.withAlphaComponent(0.8)
            starNode.geometry = sphere
            starNode.position = SCNVector3(cos(angle) * radius, sin(Float(i) * 0.5) * 0.1, sin(angle) * radius)
            containerNode.addChildNode(starNode)
        }
        
        headNode.addChildNode(containerNode)
        
        let rotateAction = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2.0, z: 0, duration: 1.2)
        containerNode.runAction(SCNAction.repeatForever(rotateAction))
    }
    
    // MARK: - Confetti Victory Explosion
    public static func spawnConfetti(at position: SCNVector3, in scene: SCNScene) {
        let confettiColors: [UIColor] = [.systemRed, .systemYellow, .systemGreen, .systemBlue, .systemPurple, .systemOrange]
        let count = 40
        
        for _ in 0..<count {
            let confettiNode = SCNNode()
            let box = SCNBox(width: 0.15, height: 0.15, length: 0.02, chamferRadius: 0)
            box.firstMaterial?.diffuse.contents = confettiColors.randomElement() ?? .systemYellow
            box.firstMaterial?.isDoubleSided = true
            confettiNode.geometry = box
            confettiNode.position = SCNVector3(
                position.x + Float.random(in: -1.0...1.0),
                position.y + Float.random(in: 1.0...2.5),
                position.z + Float.random(in: -1.0...1.0)
            )
            
            scene.rootNode.addChildNode(confettiNode)
            
            let moveUp = SCNAction.move(by: SCNVector3(
                Float.random(in: -2.5...2.5),
                Float.random(in: 2.0...4.5),
                Float.random(in: -2.5...2.5)
            ), duration: 0.6)
            moveUp.timingMode = .easeOut
            
            let fallDown = SCNAction.move(by: SCNVector3(
                Float.random(in: -1.0...1.0),
                Float.random(in: -5.0...(-3.0)),
                Float.random(in: -1.0...1.0)
            ), duration: 1.5)
            fallDown.timingMode = .easeIn
            
            let spin = SCNAction.rotateBy(
                x: CGFloat.random(in: 4...12),
                y: CGFloat.random(in: 4...12),
                z: CGFloat.random(in: 4...12),
                duration: 2.1
            )
            let fade = SCNAction.fadeOut(duration: 0.5)
            let remove = SCNAction.removeFromParentNode()
            
            confettiNode.runAction(SCNAction.sequence([
                SCNAction.group([
                    SCNAction.sequence([moveUp, fallDown]),
                    spin
                ]),
                fade,
                remove
            ]))
        }
    }
    
    // MARK: - Camera Screen Shake
    public static func shakeCamera(cameraNode: SCNNode, intensity: Float = 0.25, duration: Double = 0.25) {
        let initialPos = cameraNode.position
        let steps = 6
        var actions: [SCNAction] = []
        
        for i in 0..<steps {
            let progress = 1.0 - (Float(i) / Float(steps))
            let currIntensity = intensity * progress
            let offsetX = Float.random(in: -currIntensity...currIntensity)
            let offsetY = Float.random(in: -currIntensity...currIntensity)
            let offsetZ = Float.random(in: -currIntensity...currIntensity) * 0.5
            
            let targetPos = SCNVector3(initialPos.x + offsetX, initialPos.y + offsetY, initialPos.z + offsetZ)
            actions.append(SCNAction.move(to: targetPos, duration: duration / Double(steps)))
        }
        
        actions.append(SCNAction.move(to: initialPos, duration: 0.05))
        cameraNode.runAction(SCNAction.sequence(actions))
    }
}
