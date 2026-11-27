import SceneKit
import UIKit

public class PropsAndObstacles {
    
    // MARK: - Long Meeting Table (As seen in Video Level 4)
    public static func createMeetingTable(position: SCNVector3) -> SCNNode {
        let tableNode = SCNNode()
        tableNode.name = "meeting_table"
        tableNode.position = position
        
        // Table Top
        let topGeo = SCNBox(width: 4.2, height: 0.15, length: 1.4, chamferRadius: 0.02)
        topGeo.firstMaterial?.diffuse.contents = UIColor(hex: "#8D6E63") // Brown wood
        let topNode = SCNNode(geometry: topGeo)
        topNode.position = SCNVector3(0, 1.0, 0)
        tableNode.addChildNode(topNode)
        
        // 4 Legs
        let legPositions: [(Float, Float)] = [(-1.9, -0.55), (1.9, -0.55), (-1.9, 0.55), (1.9, 0.55)]
        for (lx, lz) in legPositions {
            let legGeo = SCNCylinder(radius: 0.05, height: 1.0)
            legGeo.firstMaterial?.diffuse.contents = UIColor(hex: "#4E342E")
            let legNode = SCNNode(geometry: legGeo)
            legNode.position = SCNVector3(lx, 0.5, lz)
            tableNode.addChildNode(legNode)
        }
        
        // Physics Body (Dynamic so it can flip over when punched!)
        let body = SCNPhysicsBody(type: .dynamic, shape: nil)
        body.mass = 35.0
        body.friction = 0.6
        body.categoryBitMask = CollisionCategory.obstacle
        body.collisionBitMask = CollisionCategory.environment | CollisionCategory.uncle | CollisionCategory.obstacle | CollisionCategory.punchGlove
        tableNode.physicsBody = body
        
        return tableNode
    }
    
    // MARK: - Stool (White frame with blue cushion as seen in Video Level 4)
    public static func createStool(position: SCNVector3) -> SCNNode {
        let stoolNode = SCNNode()
        stoolNode.name = "stool"
        stoolNode.position = position
        
        // Blue Cushion Top
        let cushion = SCNCylinder(radius: 0.32, height: 0.1)
        cushion.firstMaterial?.diffuse.contents = UIColor(hex: "#00A0E9") // Bright blue
        let cushionNode = SCNNode(geometry: cushion)
        cushionNode.position = SCNVector3(0, 0.65, 0)
        stoolNode.addChildNode(cushionNode)
        
        // White Legs
        let legPositions: [(Float, Float)] = [(-0.2, -0.2), (0.2, -0.2), (-0.2, 0.2), (0.2, 0.2)]
        for (lx, lz) in legPositions {
            let legGeo = SCNCylinder(radius: 0.03, height: 0.65)
            legGeo.firstMaterial?.diffuse.contents = UIColor.white
            let legNode = SCNNode(geometry: legGeo)
            legNode.position = SCNVector3(lx, 0.325, lz)
            stoolNode.addChildNode(legNode)
        }
        
        // Physics Body
        let body = SCNPhysicsBody(type: .dynamic, shape: nil)
        body.mass = 8.0
        body.friction = 0.5
        body.categoryBitMask = CollisionCategory.obstacle
        body.collisionBitMask = CollisionCategory.environment | CollisionCategory.uncle | CollisionCategory.obstacle | CollisionCategory.punchGlove
        stoolNode.physicsBody = body
        
        return stoolNode
    }
    
    // MARK: - Explosive TNT Barrel
    public static func createTNTBarrel(position: SCNVector3) -> SCNNode {
        let barrelNode = SCNNode()
        barrelNode.name = "tnt_barrel"
        barrelNode.position = position
        
        // Barrel Cylinder
        let cylinder = SCNCylinder(radius: 0.55, height: 1.3)
        let barrelMat = SCNMaterial()
        barrelMat.diffuse.contents = UIColor(hex: "#D32F2F")
        barrelMat.roughness.contents = 0.4
        cylinder.firstMaterial = barrelMat
        
        let bodyNode = SCNNode(geometry: cylinder)
        bodyNode.position = SCNVector3(0, 0.65, 0)
        barrelNode.addChildNode(bodyNode)
        
        // Yellow Caution Stripes
        let stripeTube = SCNTube(innerRadius: 0.555, outerRadius: 0.565, height: 0.35)
        let stripeMat = SCNMaterial()
        stripeMat.diffuse.contents = UIColor(hex: "#FFEB3B")
        stripeTube.firstMaterial = stripeMat
        let stripeNode = SCNNode(geometry: stripeTube)
        stripeNode.position = SCNVector3(0, 0.65, 0)
        barrelNode.addChildNode(stripeNode)
        
        // "TNT" Text Label
        let tntText = SCNText(string: "TNT", extrusionDepth: 0.05)
        tntText.font = UIFont.systemFont(ofSize: 0.38, weight: .black)
        tntText.firstMaterial?.diffuse.contents = UIColor.black
        let (minV, maxV) = tntText.boundingBox
        let textWidth = maxV.x - minV.x
        let textNode = SCNNode(geometry: tntText)
        textNode.position = SCNVector3(-textWidth / 2.0, 0.5, 0.57)
        barrelNode.addChildNode(textNode)
        
        let shape = SCNPhysicsShape(geometry: cylinder, options: nil)
        let physicsBody = SCNPhysicsBody(type: .dynamic, shape: shape)
        physicsBody.mass = 25.0
        physicsBody.friction = 0.8
        physicsBody.categoryBitMask = CollisionCategory.obstacle
        physicsBody.contactTestBitMask = CollisionCategory.punchGlove | CollisionCategory.uncle
        physicsBody.collisionBitMask = CollisionCategory.punchGlove | CollisionCategory.uncle | CollisionCategory.environment | CollisionCategory.obstacle
        barrelNode.physicsBody = physicsBody
        
        return barrelNode
    }
    
    // MARK: - Doghouse (Peek-a-boo shelter)
    public static func createDoghouse(position: SCNVector3) -> SCNNode {
        let houseNode = SCNNode()
        houseNode.name = "doghouse"
        houseNode.position = position
        
        let box = SCNBox(width: 2.4, height: 2.0, length: 2.4, chamferRadius: 0.05)
        let woodMat = SCNMaterial()
        woodMat.diffuse.contents = UIColor(hex: "#FFFFFF")
        box.firstMaterial = woodMat
        let boxNode = SCNNode(geometry: box)
        boxNode.position = SCNVector3(0, 1.0, 0)
        houseNode.addChildNode(boxNode)
        
        let roofGeo = SCNPyramid(width: 2.8, height: 1.1, length: 2.8)
        let roofMat = SCNMaterial()
        roofMat.diffuse.contents = UIColor(hex: "#2E7D32")
        roofGeo.firstMaterial = roofMat
        let roofNode = SCNNode(geometry: roofGeo)
        roofNode.position = SCNVector3(0, 2.0, 0)
        houseNode.addChildNode(roofNode)
        
        let archGeo = SCNCapsule(capRadius: 0.5, height: 1.2)
        let archMat = SCNMaterial()
        archMat.diffuse.contents = UIColor(hex: "#212121")
        archGeo.firstMaterial = archMat
        let archNode = SCNNode(geometry: archGeo)
        archNode.position = SCNVector3(0, 0.7, 1.21)
        houseNode.addChildNode(archNode)
        
        let signBox = SCNBox(width: 1.8, height: 0.45, length: 0.08, chamferRadius: 0.02)
        signBox.firstMaterial?.diffuse.contents = UIColor(hex: "#FFB300")
        let signNode = SCNNode(geometry: signBox)
        signNode.position = SCNVector3(0, 1.7, 1.25)
        houseNode.addChildNode(signNode)
        
        let body = SCNPhysicsBody(type: .static, shape: nil)
        body.categoryBitMask = CollisionCategory.environment
        body.collisionBitMask = CollisionCategory.uncle | CollisionCategory.punchGlove
        houseNode.physicsBody = body
        
        return houseNode
    }
    
    // MARK: - Office Desk & Swivel Chair
    public static func createOfficeDeskAndChair(position: SCNVector3) -> SCNNode {
        let officeNode = SCNNode()
        officeNode.name = "office_desk"
        officeNode.position = position
        
        let deskTop = SCNBox(width: 3.0, height: 0.12, length: 1.6, chamferRadius: 0.02)
        deskTop.firstMaterial?.diffuse.contents = UIColor(hex: "#8D6E63")
        let deskNode = SCNNode(geometry: deskTop)
        deskNode.position = SCNVector3(0, 1.1, 0)
        officeNode.addChildNode(deskNode)
        
        let legPositions: [(Float, Float)] = [(-1.3, -0.6), (1.3, -0.6), (-1.3, 0.6), (1.3, 0.6)]
        for (lx, lz) in legPositions {
            let legGeo = SCNCylinder(radius: 0.04, height: 1.1)
            legGeo.firstMaterial?.diffuse.contents = UIColor(hex: "#424242")
            let legNode = SCNNode(geometry: legGeo)
            legNode.position = SCNVector3(lx, 0.55, lz)
            officeNode.addChildNode(legNode)
        }
        
        let paper = SCNBox(width: 0.6, height: 0.02, length: 0.8, chamferRadius: 0)
        paper.firstMaterial?.diffuse.contents = UIColor.white
        let paperNode = SCNNode(geometry: paper)
        paperNode.position = SCNVector3(0.5, 1.17, 0.1)
        paperNode.eulerAngles = SCNVector3(0, 0.3, 0)
        officeNode.addChildNode(paperNode)
        
        let chairNode = SCNNode()
        chairNode.name = "swivel_chair"
        chairNode.position = SCNVector3(0, 0, -1.0)
        
        let seat = SCNBox(width: 0.9, height: 0.15, length: 0.9, chamferRadius: 0.05)
        seat.firstMaterial?.diffuse.contents = UIColor(hex: "#263238")
        let seatNode = SCNNode(geometry: seat)
        seatNode.position = SCNVector3(0, 0.7, 0)
        chairNode.addChildNode(seatNode)
        
        let backrest = SCNBox(width: 0.85, height: 1.0, length: 0.12, chamferRadius: 0.04)
        backrest.firstMaterial?.diffuse.contents = UIColor(hex: "#263238")
        let backrestNode = SCNNode(geometry: backrest)
        backrestNode.position = SCNVector3(0, 1.25, -0.4)
        chairNode.addChildNode(backrestNode)
        
        let baseStem = SCNCylinder(radius: 0.06, height: 0.65)
        baseStem.firstMaterial?.diffuse.contents = UIColor(hex: "#B0BEC5")
        let stemNode = SCNNode(geometry: baseStem)
        stemNode.position = SCNVector3(0, 0.35, 0)
        chairNode.addChildNode(stemNode)
        
        let chairPhysics = SCNPhysicsBody(type: .dynamic, shape: nil)
        chairPhysics.mass = 12.0
        chairPhysics.friction = 0.2
        chairPhysics.categoryBitMask = CollisionCategory.obstacle
        chairNode.physicsBody = chairPhysics
        
        officeNode.addChildNode(chairNode)
        
        let deskPhysics = SCNPhysicsBody(type: .static, shape: nil)
        deskPhysics.categoryBitMask = CollisionCategory.environment
        officeNode.physicsBody = deskPhysics
        
        return officeNode
    }
    
    // MARK: - Tall Pole
    public static func createTallPole(position: SCNVector3) -> SCNNode {
        let poleNode = SCNNode()
        poleNode.name = "tall_pole"
        poleNode.position = position
        
        let poleHeight: Float = 3.2
        let cylinder = SCNCylinder(radius: 0.12, height: CGFloat(poleHeight))
        let poleMat = SCNMaterial()
        poleMat.diffuse.contents = UIColor(hex: "#FFCA28")
        cylinder.firstMaterial = poleMat
        let cylinderNode = SCNNode(geometry: cylinder)
        cylinderNode.position = SCNVector3(0, poleHeight / 2.0, 0)
        poleNode.addChildNode(cylinderNode)
        
        let platform = SCNCylinder(radius: 0.45, height: 0.12)
        platform.firstMaterial?.diffuse.contents = UIColor(hex: "#424242")
        let platformNode = SCNNode(geometry: platform)
        platformNode.position = SCNVector3(0, poleHeight, 0)
        poleNode.addChildNode(platformNode)
        
        let shape = SCNPhysicsShape(geometry: cylinder, options: nil)
        let body = SCNPhysicsBody(type: .static, shape: shape)
        body.categoryBitMask = CollisionCategory.environment
        poleNode.physicsBody = body
        
        return poleNode
    }
    
    // MARK: - Trampoline
    public static func createTrampoline(position: SCNVector3) -> SCNNode {
        let trampNode = SCNNode()
        trampNode.name = "trampoline"
        trampNode.position = position
        
        let mat = SCNCylinder(radius: 1.2, height: 0.15)
        mat.firstMaterial?.diffuse.contents = UIColor(hex: "#00E5FF")
        let matNode = SCNNode(geometry: mat)
        matNode.position = SCNVector3(0, 0.4, 0)
        trampNode.addChildNode(matNode)
        
        let body = SCNPhysicsBody(type: .static, shape: nil)
        body.restitution = 1.6
        body.categoryBitMask = CollisionCategory.obstacle
        trampNode.physicsBody = body
        
        return trampNode
    }
}
