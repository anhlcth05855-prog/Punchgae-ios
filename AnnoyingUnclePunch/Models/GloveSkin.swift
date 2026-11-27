import SwiftUI
import SceneKit

public struct GloveSkin: Identifiable, Codable, Equatable {
    public let id: String
    public let name: String
    public let description: String
    public let price: Int
    public let primaryColorHex: String
    public let secondaryColorHex: String
    public let accentColorHex: String
    public let forceBonus: Float
    public let speedBonus: Float
    public let style: SkinStyle
    
    public enum SkinStyle: String, Codable {
        case classic
        case spiked
        case golden
        case cyber
        case shark
        case magic
        case flame
    }
    
    public var primaryColor: Color {
        Color(hex: primaryColorHex)
    }
    
    public var secondaryColor: Color {
        Color(hex: secondaryColorHex)
    }
    
    public var accentColor: Color {
        Color(hex: accentColorHex)
    }
    
    public var primaryUIColor: UIColor {
        UIColor(Color(hex: primaryColorHex))
    }
    
    public var secondaryUIColor: UIColor {
        UIColor(Color(hex: secondaryColorHex))
    }
    
    public var accentUIColor: UIColor {
        UIColor(Color(hex: accentColorHex))
    }
    
    public static let catalog: [GloveSkin] = [
        GloveSkin(
            id: "classic_red",
            name: "Classic Brawler",
            description: "The timeless red leather boxing glove. Perfect for everyday face punching.",
            price: 0,
            primaryColorHex: "#E53935",
            secondaryColorHex: "#D32F2F",
            accentColorHex: "#FFFFFF",
            forceBonus: 1.0,
            speedBonus: 1.0,
            style: .classic
        ),
        GloveSkin(
            id: "spiked_fury",
            name: "Iron Spikes",
            description: "Reinforced titanium knuckle guards. Sends uncles flying into outer space!",
            price: 250,
            primaryColorHex: "#37474F",
            secondaryColorHex: "#263238",
            accentColorHex: "#FF7043",
            forceBonus: 1.35,
            speedBonus: 1.1,
            style: .spiked
        ),
        GloveSkin(
            id: "golden_champ",
            name: "Golden Knockout",
            description: "Solid 24-karat gold finish. Grants +50% extra coins on every hit!",
            price: 600,
            primaryColorHex: "#FFD700",
            secondaryColorHex: "#FFA000",
            accentColorHex: "#FFF8E1",
            forceBonus: 1.5,
            speedBonus: 1.25,
            style: .golden
        ),
        GloveSkin(
            id: "cyber_neon",
            name: "Cyber Overdrive",
            description: "High-tech plasma coil fist. Accelerates punch speed to supersonic speeds.",
            price: 1000,
            primaryColorHex: "#00E5FF",
            secondaryColorHex: "#1DE9B6",
            accentColorHex: "#FF007F",
            forceBonus: 1.6,
            speedBonus: 1.5,
            style: .cyber
        ),
        GloveSkin(
            id: "boxing_shark",
            name: "Jaws of Justice",
            description: "Fierce cartoon predator teeth. Extreme knockback impulse!",
            price: 1500,
            primaryColorHex: "#0288D1",
            secondaryColorHex: "#01579B",
            accentColorHex: "#FFFFFF",
            forceBonus: 1.85,
            speedBonus: 1.2,
            style: .shark
        ),
        GloveSkin(
            id: "flame_magma",
            name: "Inferno Punch",
            description: "Blazing fire fist that leaves a trail of fiery smoke.",
            price: 2200,
            primaryColorHex: "#FF3D00",
            secondaryColorHex: "#DD2C00",
            accentColorHex: "#FFEA00",
            forceBonus: 2.1,
            speedBonus: 1.4,
            style: .flame
        )
    ]
}

// Color Hex Helper
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 255, 255, 255)
        }

        self.init(
            red: CGFloat(r) / 255.0,
            green: CGFloat(g) / 255.0,
            blue: CGFloat(b) / 255.0,
            alpha: CGFloat(a) / 255.0
        )
    }
}
