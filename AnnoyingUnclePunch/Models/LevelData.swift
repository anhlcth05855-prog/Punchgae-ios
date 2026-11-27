import Foundation
import SceneKit

// MARK: - Character Type & Pose
public enum UncleColorVariant: String, Codable, CaseIterable {
    case yellow    // Classic dog-faced yellow uncle
    case pink      // Weird pink provocative uncle
    case green     // Slime green annoying uncle (as seen in video Level 4)
    case golden    // VIP shiny golden uncle
    
    public var skinHex: String {
        switch self {
        case .yellow: return "#FFCA28"
        case .pink:   return "#F48FB1"
        case .green:  return "#66BB6A"
        case .golden: return "#FFD54F"
        }
    }
    
    public var headHex: String {
        switch self {
        case .yellow: return "#FFA000"
        case .pink:   return "#EC407A"
        case .green:  return "#43A047"
        case .golden: return "#FFB300"
        }
    }
    
    public var hairHex: String {
        return "#8D2B0B" // Reddish-brown cartoon fringe hair
    }
}

public enum UncleBehaviorRole: String, Codable {
    case standardIdle      // Standing, mocking gestures
    case tauntingDance     // Shaking hips, mocking player
    case balancingOnPole   // High wire or tall pole balance
    case sittingOnStool    // Sitting at meeting table
    case standingOnTable   // Standing on top of table dancing
    case humanPyramidBase  // Base of human tower
    case humanPyramidTop   // Top of human tower
    case doghousePeekaboo  // Inside kennel, pops head up and down
    case swivelChairBoss   // Sitting in office chair, spins
    case swingTrapeze      // Swinging left-right
    case fastRunner        // Moving back and forth
    case giantBoss         // Huge health pool, multiple hits required
}

public struct UncleSpawnConfig: Codable, Identifiable {
    public var id: String = UUID().uuidString
    public var position: [Float] // [x, y, z]
    public var rotationY: Float  // degrees
    public var scale: Float      // 1.0 = standard
    public var variant: UncleColorVariant
    public var role: UncleBehaviorRole
    public var health: Int
    
    public init(
        id: String = UUID().uuidString,
        x: Float, y: Float, z: Float,
        rotationY: Float = 0,
        scale: Float = 1.0,
        variant: UncleColorVariant = .yellow,
        role: UncleBehaviorRole = .standardIdle,
        health: Int = 1
    ) {
        self.id = id
        self.position = [x, y, z]
        self.rotationY = rotationY
        self.scale = scale
        self.variant = variant
        self.role = role
        self.health = health
    }
    
    public var scnPosition: SCNVector3 {
        SCNVector3(position[0], position[1], position[2])
    }
}

// MARK: - Obstacles & Props
public enum ObstacleType: String, Codable {
    case meetingTable      // Long wooden table (from video Level 4)
    case stool             // Stool with blue top
    case tntBarrel         // Explodes with big force when hit
    case dogHouse          // Wooden kennel shelter
    case officeDeskAndChair// Office setting
    case tallPole          // Wobbling pole
    case trampoline        // Launches characters into sky
    case brickBarrier      // Shatterable wall
}

public struct ObstacleConfig: Codable, Identifiable {
    public var id: String = UUID().uuidString
    public var type: ObstacleType
    public var position: [Float]
    public var rotationY: Float
    public var scale: Float
    
    public init(type: ObstacleType, x: Float, y: Float, z: Float, rotationY: Float = 0, scale: Float = 1.0) {
        self.id = UUID().uuidString
        self.type = type
        self.position = [x, y, z]
        self.rotationY = rotationY
        self.scale = scale
    }
    
    public var scnPosition: SCNVector3 {
        SCNVector3(position[0], position[1], position[2])
    }
}

// MARK: - Level Definition
public struct LevelData: Identifiable, Codable {
    public let id: Int
    public let title: String
    public let subtitle: String
    public let themeName: String
    public let uncles: [UncleSpawnConfig]
    public let obstacles: [ObstacleConfig]
    public let requiredKOs: Int
    public let rewardCoins: Int
    
    public init(
        id: Int,
        title: String,
        subtitle: String,
        themeName: String = "rooftop",
        uncles: [UncleSpawnConfig],
        obstacles: [ObstacleConfig] = [],
        rewardCoins: Int = 100
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.themeName = themeName
        self.uncles = uncles
        self.obstacles = obstacles
        self.requiredKOs = uncles.count
        self.rewardCoins = rewardCoins
    }
}

// MARK: - Level Catalog & Dynamic Generator
public struct LevelProvider {
    public static func getLevel(number: Int) -> LevelData {
        if number <= 8 {
            return handcraftedLevels[number - 1]
        } else {
            return generateProceduralLevel(number: number)
        }
    }
    
    public static let handcraftedLevels: [LevelData] = [
        // Level 1: Pink Uncle standing/kneeling (matching video Level 1)
        LevelData(
            id: 1,
            title: "Level 1: Annoying Neighbor",
            subtitle: "Teach this smug uncle a lesson!",
            themeName: "rooftop",
            uncles: [
                UncleSpawnConfig(x: 0.0, y: 0.0, z: -5.0, rotationY: 0, scale: 1.0, variant: .pink, role: .standardIdle)
            ],
            obstacles: []
        ),
        
        // Level 2: Two uncles posing (matching video Level 2)
        LevelData(
            id: 2,
            title: "Level 2: Dynamic Duo",
            subtitle: "Two annoying uncles! Knock them out!",
            themeName: "rooftop",
            uncles: [
                UncleSpawnConfig(x: -1.0, y: 0.0, z: -5.5, rotationY: 15, scale: 1.0, variant: .yellow, role: .tauntingDance),
                UncleSpawnConfig(x: 1.0, y: 0.0, z: -5.5, rotationY: -15, scale: 1.0, variant: .pink, role: .tauntingDance)
            ],
            obstacles: []
        ),
        
        // Level 3: High pole balancing uncle
        LevelData(
            id: 3,
            title: "Level 3: The Pole Vaulter",
            subtitle: "He thinks he's safe up there. Knock him down!",
            themeName: "courtyard",
            uncles: [
                UncleSpawnConfig(x: 0.0, y: 3.2, z: -6.0, rotationY: 0, scale: 1.0, variant: .pink, role: .balancingOnPole)
            ],
            obstacles: [
                ObstacleConfig(type: .tallPole, x: 0.0, y: 0.0, z: -6.0)
            ]
        ),
        
        // Level 4: Board Meeting with Table & Stools (matching video Level 4)
        LevelData(
            id: 4,
            title: "Level 4: The Board Meeting",
            subtitle: "Green uncles sitting at table, one standing on top dancing!",
            themeName: "office",
            uncles: [
                UncleSpawnConfig(x: -1.3, y: 0.0, z: -5.5, rotationY: 0, scale: 0.95, variant: .green, role: .sittingOnStool),
                UncleSpawnConfig(x: 0.0, y: 0.0, z: -5.5, rotationY: 0, scale: 0.95, variant: .green, role: .sittingOnStool),
                UncleSpawnConfig(x: 1.3, y: 0.0, z: -5.5, rotationY: 0, scale: 0.95, variant: .green, role: .sittingOnStool),
                UncleSpawnConfig(x: 0.0, y: 1.1, z: -5.5, rotationY: 0, scale: 1.0, variant: .green, role: .standingOnTable)
            ],
            obstacles: [
                ObstacleConfig(type: .meetingTable, x: 0.0, y: 0.0, z: -5.5),
                ObstacleConfig(type: .stool, x: -1.3, y: 0.0, z: -5.5),
                ObstacleConfig(type: .stool, x: 0.0, y: 0.0, z: -5.5),
                ObstacleConfig(type: .stool, x: 1.3, y: 0.0, z: -5.5)
            ]
        ),
        
        // Level 5: Human Pyramid - 3 uncles stacked!
        LevelData(
            id: 5,
            title: "Level 5: The Acrobats",
            subtitle: "Hit the base uncle to bring down the whole stack!",
            themeName: "gym",
            uncles: [
                UncleSpawnConfig(x: -0.9, y: 0.0, z: -5.5, rotationY: 15, scale: 1.0, variant: .yellow, role: .humanPyramidBase),
                UncleSpawnConfig(x: 0.9, y: 0.0, z: -5.5, rotationY: -15, scale: 1.0, variant: .pink, role: .humanPyramidBase),
                UncleSpawnConfig(x: 0.0, y: 2.1, z: -5.5, rotationY: 0, scale: 1.0, variant: .yellow, role: .humanPyramidTop)
            ],
            obstacles: []
        ),
        
        // Level 6: Doghouse Peek-a-boo
        LevelData(
            id: 6,
            title: "Level 6: Doghouse Mischief",
            subtitle: "Time your punch as the annoying uncle peeks out!",
            themeName: "courtyard",
            uncles: [
                UncleSpawnConfig(x: 0.0, y: 0.2, z: -5.0, rotationY: 0, scale: 0.9, variant: .yellow, role: .doghousePeekaboo)
            ],
            obstacles: [
                ObstacleConfig(type: .dogHouse, x: 0.0, y: 0.0, z: -5.0)
            ]
        ),
        
        // Level 7: TNT Chaos
        LevelData(
            id: 7,
            title: "Level 7: Explosive Reaction",
            subtitle: "Punch the red TNT barrel to trigger a huge blast!",
            themeName: "rooftop",
            uncles: [
                UncleSpawnConfig(x: -1.2, y: 0.0, z: -6.0, rotationY: 20, scale: 1.0, variant: .yellow, role: .standardIdle),
                UncleSpawnConfig(x: 1.2, y: 0.0, z: -6.0, rotationY: -20, scale: 1.0, variant: .pink, role: .standardIdle)
            ],
            obstacles: [
                ObstacleConfig(type: .tntBarrel, x: 0.0, y: 0.0, z: -5.8)
            ]
        ),
        
        // Level 8: Mega Boss Uncle
        LevelData(
            id: 8,
            title: "Level 8: The Mega Uncle",
            subtitle: "Colossal uncle with massive resilience. 3 hard hits required!",
            themeName: "rooftop",
            uncles: [
                UncleSpawnConfig(x: 0.0, y: 0.0, z: -6.5, rotationY: 0, scale: 1.8, variant: .golden, role: .giantBoss, health: 3)
            ],
            obstacles: [
                ObstacleConfig(type: .tntBarrel, x: -2.0, y: 0.0, z: -5.5),
                ObstacleConfig(type: .tntBarrel, x: 2.0, y: 0.0, z: -5.5)
            ]
        )
    ]
    
    // Dynamic Level Generation for Levels 9 ... 500+
    public static func generateProceduralLevel(number: Int) -> LevelData {
        let themes = ["rooftop", "courtyard", "gym", "office", "poolside"]
        let theme = themes[(number % themes.count)]
        
        let uncleCount = min(2 + (number % 4), 5)
        var uncles: [UncleSpawnConfig] = []
        var obstacles: [ObstacleConfig] = []
        
        let variants: [UncleColorVariant] = [.yellow, .pink, .golden, .green]
        let roles: [UncleBehaviorRole] = [.standardIdle, .tauntingDance, .fastRunner, .swingTrapeze]
        
        let startX: Float = -Float(uncleCount - 1) * 0.9
        for i in 0..<uncleCount {
            let x = startX + Float(i) * 1.8
            let z: Float = -5.5 - Float(i % 2) * 1.0
            let variant = variants[(i + number) % variants.count]
            let role = roles[(i + number) % roles.count]
            
            uncles.append(
                UncleSpawnConfig(
                    x: x,
                    y: 0.0,
                    z: z,
                    rotationY: Float.random(in: -25...25),
                    scale: Float.random(in: 0.95...1.15),
                    variant: variant,
                    role: role,
                    health: (number > 20 && i == 0) ? 2 : 1
                )
            )
        }
        
        if number % 2 == 0 {
            obstacles.append(ObstacleConfig(type: .tntBarrel, x: 0.0, y: 0.0, z: -5.0))
        }
        if number % 3 == 0 {
            obstacles.append(ObstacleConfig(type: .trampoline, x: 1.5, y: 0.0, z: -4.5))
        }
        
        return LevelData(
            id: number,
            title: "Level \(number)",
            subtitle: "Knock out all \(uncleCount) annoying uncles!",
            themeName: theme,
            uncles: uncles,
            obstacles: obstacles,
            rewardCoins: 100 + (number * 10)
        )
    }
}
