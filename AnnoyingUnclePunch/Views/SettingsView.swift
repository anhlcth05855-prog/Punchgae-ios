import SwiftUI

public struct SettingsView: View {
    @ObservedObject var gameState: GameState
    @Environment(\.presentationMode) var presentationMode
    @State private var showResetAlert = false
    
    public var body: some View {
        NavigationView {
            Form {
                Section(header: Text("GAMEPLAY SETTINGS")) {
                    Toggle("Sound Effects", isOn: $gameState.soundEnabled)
                    Toggle("Haptic Feedback", isOn: $gameState.hapticsEnabled)
                }
                
                Section(header: Text("HOW TO PLAY")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("🥊 **Tap** anywhere to immediately throw an elastic punch!")
                        Text("🎯 **Drag** to aim your boxing glove crosshair and release to punch!")
                        Text("💥 Knock all the annoying uncles off platforms, out of doghouses, or off chairs to clear levels!")
                        Text("🧨 Punch **TNT Barrels** for massive explosive multi-knockouts!")
                    }
                    .font(.system(size: 14))
                    .padding(.vertical, 4)
                }
                
                Section(header: Text("PROGRESS DATA")) {
                    Button(role: .destructive, action: {
                        showResetAlert = true
                    }) {
                        Text("Reset All Game Progress")
                    }
                }
                
                Section(header: Text("ABOUT")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0 (Native Swift)")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .alert(isPresented: $showResetAlert) {
                Alert(
                    title: Text("Reset Progress?"),
                    message: Text("This will reset your levels, coins, and upgrades."),
                    primaryButton: .destructive(Text("Reset")) {
                        gameState.resetProgress()
                        GameEngine.shared.loadActiveLevel()
                    },
                    secondaryButton: .cancel()
                )
            }
        }
    }
}
