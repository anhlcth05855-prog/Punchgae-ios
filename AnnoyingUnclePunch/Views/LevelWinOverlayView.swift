import SwiftUI

public struct LevelWinOverlayView: View {
    @ObservedObject var gameState: GameState
    @State private var showAnimation: Bool = false
    @State private var starScale: [CGFloat] = [0.0, 0.0, 0.0]
    
    public var body: some View {
        ZStack {
            // Dark Backdrop
            Color.black.opacity(0.65)
                .edgesIgnoringSafeArea(.all)
            
            // Victory Card
            VStack(spacing: 20) {
                // Header
                Text("LEVEL CLEARED!")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundColor(.yellow)
                    .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 3)
                
                // Stars
                HStack(spacing: 16) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: "star.fill")
                            .font(.system(size: 42))
                            .foregroundColor(.yellow)
                            .shadow(color: .orange, radius: 8, x: 0, y: 0)
                            .scaleEffect(starScale[i])
                    }
                }
                .padding(.vertical, 8)
                
                // Uncle K.O. summary
                VStack(spacing: 8) {
                    Text("\(gameState.totalUnclesInLevel) ANNOYING UNCLES OUT COLD!")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    
                    // Reward
                    HStack(spacing: 8) {
                        Image(systemName: "circle.circle.fill")
                            .foregroundColor(.yellow)
                            .font(.system(size: 20))
                        Text("+\(gameState.activeLevelData.rewardCoins) COINS")
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundColor(.yellow)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.white.opacity(0.12)))
                }
                
                // Action Buttons
                VStack(spacing: 12) {
                    // Next Level Button
                    Button(action: {
                        HapticFeedbackManager.shared.buttonTap()
                        gameState.advanceToNextLevel()
                        GameEngine.shared.loadActiveLevel()
                    }) {
                        HStack(spacing: 10) {
                            Text("NEXT LEVEL")
                                .font(.system(size: 20, weight: .black, design: .rounded))
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.system(size: 22))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "#43A047"), Color(hex: "#2E7D32")],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(18)
                        .shadow(color: Color.green.opacity(0.4), radius: 6, x: 0, y: 4)
                    }
                    
                    // Replay Level Button
                    Button(action: {
                        HapticFeedbackManager.shared.buttonTap()
                        gameState.restartCurrentLevel()
                        GameEngine.shared.loadActiveLevel()
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.counterclockwise")
                            Text("REPLAY")
                        }
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.vertical, 8)
                    }
                }
                .padding(.horizontal, 12)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color(hex: "#1E1E24"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(Color.white.opacity(0.15), lineWidth: 2)
                    )
            )
            .padding(.horizontal, 32)
            .scaleEffect(showAnimation ? 1.0 : 0.6)
            .opacity(showAnimation ? 1.0 : 0.0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                showAnimation = true
            }
            for i in 0..<3 {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6).delay(0.2 + Double(i) * 0.15)) {
                    starScale[i] = 1.0
                }
            }
        }
    }
}
