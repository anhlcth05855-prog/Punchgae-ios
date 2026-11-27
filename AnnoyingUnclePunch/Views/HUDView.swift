import SwiftUI

public struct HUDView: View {
    @ObservedObject var gameState: GameState
    @Binding var isAiming: Bool
    @Binding var aimPosition: CGPoint
    @State private var hasTappedOnce: Bool = false
    @State private var handBobOffset: CGFloat = 0.0
    
    public var body: some View {
        ZStack {
            // MARK: - Top UI Bar matching the Video Layout
            VStack {
                HStack(alignment: .top) {
                    // Left Column: Blue Rounded Square Buttons (Settings & Glove Shop)
                    VStack(spacing: 8) {
                        // Settings Button
                        Button(action: {
                            HapticFeedbackManager.shared.buttonTap()
                            gameState.showSettingsSheet = true
                        }) {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .background(Color(hex: "#00A0E9"))
                                .cornerRadius(12)
                                .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                        }
                        
                        // Glove Armory Button
                        Button(action: {
                            HapticFeedbackManager.shared.buttonTap()
                            gameState.showShopSheet = true
                        }) {
                            Image(systemName: "hand.raised.fill")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .background(Color(hex: "#00A0E9"))
                                .cornerRadius(12)
                                .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                        }
                    }
                    
                    Spacer()
                    
                    // Center: Level Text
                    Text("Level \(gameState.currentLevelNumber)")
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: Color.black.opacity(0.4), radius: 3, x: 0, y: 2)
                        .padding(.top, 4)
                    
                    Spacer()
                    
                    // Right: Uncle Target Badge Card
                    VStack(spacing: 2) {
                        // Uncle Cartoon Face Icon
                        ZStack {
                            Circle()
                                .fill(Color(hex: "#FFA000"))
                                .frame(width: 32, height: 32)
                            
                            // Eyes & Tongue
                            HStack(spacing: 4) {
                                Circle().fill(Color.white).frame(width: 7, height: 7)
                                Circle().fill(Color.white).frame(width: 7, height: 7)
                            }
                            .offset(y: -3)
                            
                            // Tongue
                            Capsule()
                                .fill(Color.red)
                                .frame(width: 6, height: 9)
                                .offset(x: 2, y: 6)
                        }
                        
                        // Remaining count number
                        Text("\(max(0, gameState.totalUnclesInLevel - gameState.knockedOutUncles))")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundColor(.black.opacity(0.8))
                    }
                    .frame(width: 52, height: 56)
                    .background(Color.white.opacity(0.92))
                    .cornerRadius(14)
                    .shadow(color: .black.opacity(0.18), radius: 3, x: 0, y: 2)
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                
                // MARK: - Center "Tap To Hit" Prompt with Animated Hand (from Video)
                if !hasTappedOnce && gameState.knockedOutUncles == 0 {
                    VStack(spacing: 12) {
                        Text("Tap To Hit")
                            .font(.system(size: 32, weight: .black, design: .rounded))
                            .foregroundColor(Color.black.opacity(0.65))
                            .shadow(color: .white.opacity(0.5), radius: 2, x: 0, y: 1)
                        
                        // Bouncing Cartoon Pointer Hand
                        Image(systemName: "hand.point.up.left.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.35), radius: 4, x: 0, y: 2)
                            .offset(x: handBobOffset, y: handBobOffset)
                    }
                    .padding(.top, 40)
                    .transition(.opacity)
                }
                
                Spacer()
            }
            
            // MARK: - Aiming Crosshair / Reticle Overlay
            if isAiming {
                Circle()
                    .strokeBorder(Color.red, lineWidth: 3)
                    .background(Circle().fill(Color.red.opacity(0.18)))
                    .frame(width: 50, height: 50)
                    .overlay(
                        VStack {
                            Rectangle().fill(Color.white).frame(width: 2, height: 10)
                            Spacer()
                            Rectangle().fill(Color.white).frame(width: 2, height: 10)
                        }
                    )
                    .overlay(
                        HStack {
                            Rectangle().fill(Color.white).frame(width: 10, height: 2)
                            Spacer()
                            Rectangle().fill(Color.white).frame(width: 10, height: 2)
                        }
                    )
                    .position(aimPosition)
                    .allowsHitTesting(false)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                handBobOffset = -8.0
            }
        }
        .onChange(of: isAiming) { aiming in
            if aiming { hasTappedOnce = true }
        }
        .onChange(of: gameState.knockedOutUncles) { count in
            if count > 0 { hasTappedOnce = true }
        }
    }
}
