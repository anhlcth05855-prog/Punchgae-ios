import SwiftUI

public struct ShopView: View {
    @ObservedObject var gameState: GameState
    @Environment(\.presentationMode) var presentationMode
    
    public var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header Coin Balance
                    HStack {
                        Spacer()
                        HStack(spacing: 6) {
                            Image(systemName: "circle.circle.fill")
                                .foregroundColor(.yellow)
                                .font(.system(size: 20))
                            Text("\(gameState.coins)")
                                .font(.system(size: 22, weight: .heavy, design: .rounded))
                                .foregroundColor(.primary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.yellow.opacity(0.15)))
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    // SECTION 1: PERMANENT UPGRADES
                    VStack(alignment: .leading, spacing: 14) {
                        Text("POWER UPGRADES")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        VStack(spacing: 12) {
                            upgradeRow(
                                title: "Punch Force",
                                level: gameState.punchForceLevel,
                                icon: "bolt.fill",
                                color: .red,
                                cost: gameState.upgradeCost(for: gameState.punchForceLevel),
                                canUpgrade: gameState.canUpgradeForce(),
                                onUpgrade: { gameState.upgradeForce() }
                            )
                            
                            upgradeRow(
                                title: "Punch Speed",
                                level: gameState.punchSpeedLevel,
                                icon: "hare.fill",
                                color: .blue,
                                cost: gameState.upgradeCost(for: gameState.punchSpeedLevel),
                                canUpgrade: gameState.canUpgradeSpeed(),
                                onUpgrade: { gameState.upgradeSpeed() }
                            )
                            
                            upgradeRow(
                                title: "Elastic Reach",
                                level: gameState.armReachLevel,
                                icon: "arrow.up.left.and.arrow.down.right",
                                color: .purple,
                                cost: gameState.upgradeCost(for: gameState.armReachLevel),
                                canUpgrade: gameState.canUpgradeReach(),
                                onUpgrade: { gameState.upgradeReach() }
                            )
                        }
                        .padding(.horizontal)
                    }
                    
                    // SECTION 2: GLOVE SKINS
                    VStack(alignment: .leading, spacing: 14) {
                        Text("BOXING GLOVE SKINS")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(GloveSkin.catalog) { skin in
                                skinCard(skin: skin)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 30)
            }
            .navigationTitle("Glove Armory")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .font(.system(size: 17, weight: .bold))
                }
            }
        }
    }
    
    // Upgrade Row View
    @ViewBuilder
    private func upgradeRow(
        title: String,
        level: Int,
        icon: String,
        color: Color,
        cost: Int,
        canUpgrade: Bool,
        onUpgrade: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
                .background(Circle().fill(color))
            
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                Text("Level \(level)")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: {
                HapticFeedbackManager.shared.buttonTap()
                SoundManager.shared.playCoin()
                onUpgrade()
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "circle.circle.fill")
                        .foregroundColor(.yellow)
                        .font(.system(size: 14))
                    Text("\(cost)")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(canUpgrade ? Color.accentColor : Color.gray.opacity(0.3)))
                .foregroundColor(.white)
            }
            .disabled(!canUpgrade)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(UIColor.secondarySystemBackground))
        )
    }
    
    // Skin Card View
    @ViewBuilder
    private func skinCard(skin: GloveSkin) -> some View {
        let isSelected = gameState.selectedGloveId == skin.id
        let isUnlocked = gameState.isSkinUnlocked(skin)
        let canBuy = gameState.coins >= skin.price
        
        VStack(spacing: 12) {
            // Preview Circle
            Circle()
                .fill(skin.primaryColor)
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 28))
                        .foregroundColor(skin.accentColor)
                )
                .overlay(
                    Circle().stroke(Color.white.opacity(0.3), lineWidth: 2)
                )
            
            // Name & Info
            VStack(spacing: 4) {
                Text(skin.name)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .lineLimit(1)
                
                Text("Force x\(String(format: "%.1f", skin.forceBonus))")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            
            // Action Button
            if isSelected {
                Text("EQUIPPED")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(.green)
                    .padding(.vertical, 8)
            } else if isUnlocked {
                Button(action: {
                    HapticFeedbackManager.shared.buttonTap()
                    gameState.selectSkin(skin)
                }) {
                    Text("EQUIP")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.blue))
                }
            } else {
                Button(action: {
                    HapticFeedbackManager.shared.buttonTap()
                    SoundManager.shared.playCoin()
                    gameState.buySkin(skin)
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "circle.circle.fill")
                            .foregroundColor(.yellow)
                            .font(.system(size: 13))
                        Text("\(skin.price)")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(canBuy ? Color.orange : Color.gray.opacity(0.4)))
                }
                .disabled(!canBuy)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(UIColor.secondarySystemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(isSelected ? Color.green : Color.clear, lineWidth: 2)
                )
        )
    }
}
