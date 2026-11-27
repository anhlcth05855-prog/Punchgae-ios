import SwiftUI

public struct MainGameView: View {
    @StateObject private var gameState = GameState.shared
    @State private var isAiming: Bool = false
    @State private var aimPosition: CGPoint = .zero
    
    public var body: some View {
        ZStack {
            // 3D SceneKit Viewport
            GameSceneRepresentable(
                gameState: gameState,
                onTouchAim: { pos in
                    isAiming = true
                    aimPosition = pos
                },
                onTouchRelease: { _ in
                    isAiming = false
                }
            )
            .edgesIgnoringSafeArea(.all)
            
            // HUD Layer (Top bar, bottom instructions, aiming reticle)
            HUDView(
                gameState: gameState,
                isAiming: $isAiming,
                aimPosition: $aimPosition
            )
            
            // Level Win Victory Dialog Overlay
            if gameState.isLevelWon {
                LevelWinOverlayView(gameState: gameState)
                    .transition(.opacity)
            }
        }
        .sheet(isPresented: $gameState.showShopSheet) {
            ShopView(gameState: gameState)
        }
        .sheet(isPresented: $gameState.showSettingsSheet) {
            SettingsView(gameState: gameState)
        }
    }
}
