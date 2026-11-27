import SceneKit
import UIKit

public class LevelBuilder {
    
    public static func buildLevelEnvironment(level: LevelData, in scene: SCNScene) -> (uncles: [RagdollCharacterNode], obstacles: [SCNNode]) {
        // Clear previous dynamic level nodes
        scene.rootNode.childNodes.forEach { node in
            if node.name?.starts(with: "uncle_") == true ||
                node.name == "meeting_table" ||
                node.name == "stool" ||
                node.name == "tnt_barrel" ||
                node.name == "doghouse" ||
                node.name == "office_desk" ||
                node.name == "tall_pole" ||
                node.name == "trampoline" ||
                node.name == "environment_floor" ||
                node.name == "environment_backdrop" {
                node.removeFromParentNode()
            }
        }
        
        // 1. Build Floor
        buildFloor(for: level.themeName, in: scene)
        
        // 2. Build Backdrop
        buildBackdrop(for: level.themeName, in: scene)
        
        // 3. Spawn Obstacles
        var spawnedObstacles: [SCNNode] = []
        for obsConfig in level.obstacles {
            let obsNode: SCNNode
            switch obsConfig.type {
            case .meetingTable:
                obsNode = PropsAndObstacles.createMeetingTable(position: obsConfig.scnPosition)
            case .stool:
                obsNode = PropsAndObstacles.createStool(position: obsConfig.scnPosition)
            case .tntBarrel:
                obsNode = PropsAndObstacles.createTNTBarrel(position: obsConfig.scnPosition)
            case .dogHouse:
                obsNode = PropsAndObstacles.createDoghouse(position: obsConfig.scnPosition)
            case .officeDeskAndChair:
                obsNode = PropsAndObstacles.createOfficeDeskAndChair(position: obsConfig.scnPosition)
            case .tallPole:
                obsNode = PropsAndObstacles.createTallPole(position: obsConfig.scnPosition)
            case .trampoline:
                obsNode = PropsAndObstacles.createTrampoline(position: obsConfig.scnPosition)
            case .brickBarrier:
                obsNode = PropsAndObstacles.createTNTBarrel(position: obsConfig.scnPosition)
            }
            obsNode.scale = SCNVector3(obsConfig.scale, obsConfig.scale, obsConfig.scale)
            obsNode.eulerAngles.y = obsConfig.rotationY * .pi / 180.0
            scene.rootNode.addChildNode(obsNode)
            spawnedObstacles.append(obsNode)
        }
        
        // 4. Spawn Uncles
        var spawnedUncles: [RagdollCharacterNode] = []
        for uncleConfig in level.uncles {
            let uncle = RagdollCharacterNode(config: uncleConfig)
            scene.rootNode.addChildNode(uncle)
            spawnedUncles.append(uncle)
        }
        
        return (spawnedUncles, spawnedObstacles)
    }
    
    // MARK: - Floor Construction
    private static func buildFloor(for theme: String, in scene: SCNScene) {
        let floorGeo = SCNFloor()
        floorGeo.reflectivity = 0.05
        
        let floorMat = SCNMaterial()
        floorMat.diffuse.contents = UIColor(hex: "#F5F5F5") // Clean grid floor as in video
        floorGeo.firstMaterial = floorMat
        
        let floorNode = SCNNode(geometry: floorGeo)
        floorNode.name = "environment_floor"
        floorNode.position = SCNVector3(0, 0, 0)
        
        let floorBody = SCNPhysicsBody(type: .static, shape: nil)
        floorBody.categoryBitMask = CollisionCategory.environment
        floorBody.collisionBitMask = CollisionCategory.uncle | CollisionCategory.obstacle | CollisionCategory.debris
        floorNode.physicsBody = floorBody
        
        scene.rootNode.addChildNode(floorNode)
        
        // Add subtle grid lines on the platform (exact match with video)
        let gridPlane = SCNPlane(width: 16, height: 18)
        let gridMat = SCNMaterial()
        gridMat.diffuse.contents = UIColor.black.withAlphaComponent(0.04)
        gridPlane.firstMaterial = gridMat
        let gridNode = SCNNode(geometry: gridPlane)
        gridNode.eulerAngles.x = -.pi / 2.0
        gridNode.position = SCNVector3(0, 0.002, -5.0)
        gridNode.name = "environment_floor"
        scene.rootNode.addChildNode(gridNode)
    }
    
    // MARK: - Backdrop Construction
    private static func buildBackdrop(for theme: String, in scene: SCNScene) {
        let backdropGeo = SCNPlane(width: 40, height: 25)
        let mat = SCNMaterial()
        mat.diffuse.contents = UIColor(hex: "#E0F2F1") // Light clean background as in video
        backdropGeo.firstMaterial = mat
        
        let backdropNode = SCNNode(geometry: backdropGeo)
        backdropNode.name = "environment_backdrop"
        backdropNode.position = SCNVector3(0, 8, -16)
        scene.rootNode.addChildNode(backdropNode)
    }
}
