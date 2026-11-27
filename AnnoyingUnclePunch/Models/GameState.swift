import Foundation
import SwiftUI
import Combine

@MainActor
public class GameState: ObservableObject {
    public static let shared = GameState()
    
    // Game Progression
    @Published public var currentLevelNumber: Int {
        didSet { UserDefaults.standard.set(currentLevelNumber, forKey: "saved_currentLevelNumber") }
    }
    @Published public var coins: Int {
        didSet { UserDefaults.standard.set(coins, forKey: "saved_coins") }
    }
    @Published public var trophies: Int {
        didSet { UserDefaults.standard.set(trophies, forKey: "saved_trophies") }
    }
    
    // Cosmetics & Upgrades
    @Published public var selectedGloveId: String {
        didSet { UserDefaults.standard.set(selectedGloveId, forKey: "saved_selectedGloveId") }
    }
    @Published public var unlockedGloveIds: [String] {
        didSet { UserDefaults.standard.set(unlockedGloveIds, forKey: "saved_unlockedGloveIds") }
    }
    
    @Published public var punchForceLevel: Int {
        didSet { UserDefaults.standard.set(punchForceLevel, forKey: "saved_punchForceLevel") }
    }
    @Published public var punchSpeedLevel: Int {
        didSet { UserDefaults.standard.set(punchSpeedLevel, forKey: "saved_punchSpeedLevel") }
    }
    @Published public var armReachLevel: Int {
        didSet { UserDefaults.standard.set(armReachLevel, forKey: "saved_armReachLevel") }
    }
    
    // Preferences
    @Published public var soundEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: "saved_soundEnabled") }
    }
    @Published public var hapticsEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: "saved_hapticsEnabled") }
    }
    
    // Active Match State
    @Published public var activeLevelData: LevelData
    @Published public var knockedOutUncles: Int = 0
    @Published public var totalUnclesInLevel: Int = 1
    @Published public var comboCount: Int = 0
    @Published public var isLevelWon: Bool = false
    @Published public var showShopSheet: Bool = false
    @Published public var showSettingsSheet: Bool = false
    @Published public var lastKnockoutMessage: String? = nil
    
    public init() {
        let defaults = UserDefaults.standard
        let savedLevel = defaults.integer(forKey: "saved_currentLevelNumber")
        self.currentLevelNumber = savedLevel > 0 ? savedLevel : 1
        
        let savedCoins = defaults.object(forKey: "saved_coins") as? Int
        self.coins = savedCoins ?? 150 // Starting starter bonus!
        
        let savedTrophies = defaults.integer(forKey: "saved_trophies")
        self.trophies = savedTrophies > 0 ? savedTrophies : 448
        
        self.selectedGloveId = defaults.string(forKey: "saved_selectedGloveId") ?? "classic_red"
        
        if let savedUnlocked = defaults.stringArray(forKey: "saved_unlockedGloveIds") {
            self.unlockedGloveIds = savedUnlocked
        } else {
            self.unlockedGloveIds = ["classic_red"]
        }
        
        let savedForce = defaults.integer(forKey: "saved_punchForceLevel")
        self.punchForceLevel = savedForce > 0 ? savedForce : 1
        
        let savedSpeed = defaults.integer(forKey: "saved_punchSpeedLevel")
        self.punchSpeedLevel = savedSpeed > 0 ? savedSpeed : 1
        
        let savedReach = defaults.integer(forKey: "saved_armReachLevel")
        self.armReachLevel = savedReach > 0 ? savedReach : 1
        
        self.soundEnabled = defaults.object(forKey: "saved_soundEnabled") as? Bool ?? true
        self.hapticsEnabled = defaults.object(forKey: "saved_hapticsEnabled") as? Bool ?? true
        
        let initialLevel = LevelProvider.getLevel(number: currentLevelNumber > 0 ? currentLevelNumber : 1)
        self.activeLevelData = initialLevel
        self.totalUnclesInLevel = initialLevel.uncles.count
    }
    
    // MARK: - Selected Skin
    public var selectedSkin: GloveSkin {
        GloveSkin.catalog.first(where: { $0.id == selectedGloveId }) ?? GloveSkin.catalog[0]
    }
    
    // Multipliers based on upgrades and skin
    public var effectiveForceMultiplier: Float {
        let baseBonus = selectedSkin.forceBonus
        let upgradeMultiplier = 1.0 + (Float(punchForceLevel - 1) * 0.15)
        return baseBonus * upgradeMultiplier
    }
    
    public var effectiveSpeedMultiplier: Float {
        let baseBonus = selectedSkin.speedBonus
        let upgradeMultiplier = 1.0 + (Float(punchSpeedLevel - 1) * 0.12)
        return baseBonus * upgradeMultiplier
    }
    
    public var effectiveReachMultiplier: Float {
        1.0 + (Float(armReachLevel - 1) * 0.10)
    }
    
    // Upgrade costs
    public func upgradeCost(for level: Int) -> Int {
        return level * 120
    }
    
    public func canUpgradeForce() -> Bool {
        coins >= upgradeCost(for: punchForceLevel)
    }
    public func upgradeForce() {
        let cost = upgradeCost(for: punchForceLevel)
        if coins >= cost {
            coins -= cost
            punchForceLevel += 1
        }
    }
    
    public func canUpgradeSpeed() -> Bool {
        coins >= upgradeCost(for: punchSpeedLevel)
    }
    public func upgradeSpeed() {
        let cost = upgradeCost(for: punchSpeedLevel)
        if coins >= cost {
            coins -= cost
            punchSpeedLevel += 1
        }
    }
    
    public func canUpgradeReach() -> Bool {
        coins >= upgradeCost(for: armReachLevel)
    }
    public func upgradeReach() {
        let cost = upgradeCost(for: armReachLevel)
        if coins >= cost {
            coins -= cost
            armReachLevel += 1
        }
    }
    
    // Skin actions
    public func isSkinUnlocked(_ skin: GloveSkin) -> Bool {
        unlockedGloveIds.contains(skin.id)
    }
    
    public func buySkin(_ skin: GloveSkin) {
        guard !isSkinUnlocked(skin), coins >= skin.price else { return }
        coins -= skin.price
        unlockedGloveIds.append(skin.id)
        selectedGloveId = skin.id
    }
    
    public func selectSkin(_ skin: GloveSkin) {
        guard isSkinUnlocked(skin) else { return }
        selectedGloveId = skin.id
    }
    
    // Gameplay Event Triggers
    public func recordUncleKnockout() {
        knockedOutUncles += 1
        comboCount += 1
        
        let rewardPerKO = 25 * (comboCount > 1 ? comboCount : 1)
        coins += rewardPerKO
        
        let cheers = ["WHAM!", "K.O.!", "POW!", "OUT COLD!", "SMACKDOWN!"]
        lastKnockoutMessage = cheers.randomElement()
        
        if knockedOutUncles >= totalUnclesInLevel {
            triggerLevelWin()
        }
    }
    
    public func triggerLevelWin() {
        guard !isLevelWon else { return }
        isLevelWon = true
        trophies += 5
        coins += activeLevelData.rewardCoins
    }
    
    public func advanceToNextLevel() {
        currentLevelNumber += 1
        loadLevel(number: currentLevelNumber)
    }
    
    public func restartCurrentLevel() {
        loadLevel(number: currentLevelNumber)
    }
    
    public func loadLevel(number: Int) {
        let newLevel = LevelProvider.getLevel(number: number)
        self.activeLevelData = newLevel
        self.totalUnclesInLevel = newLevel.uncles.count
        self.knockedOutUncles = 0
        self.comboCount = 0
        self.isLevelWon = false
        self.lastKnockoutMessage = nil
    }
    
    public func resetProgress() {
        currentLevelNumber = 1
        coins = 150
        trophies = 448
        selectedGloveId = "classic_red"
        unlockedGloveIds = ["classic_red"]
        punchForceLevel = 1
        punchSpeedLevel = 1
        armReachLevel = 1
        loadLevel(number: 1)
    }
}
