import SwiftUI
import SceneKit

public struct GameSceneRepresentable: UIViewRepresentable {
    @ObservedObject var gameState: GameState
    let onTouchAim: (CGPoint) -> Void
    let onTouchRelease: (CGPoint) -> Void
    
    public func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = GameEngine.shared.scene
        scnView.autoenablesDefaultLighting = false
        scnView.antialiasingMode = .multisampling4X
        scnView.preferredFramesPerSecond = 60
        scnView.backgroundColor = UIColor(hex: "#E0F7FA")
        scnView.isMultipleTouchEnabled = false
        
        GameEngine.shared.sceneView = scnView
        GameEngine.shared.loadActiveLevel()
        
        // Gesture Recognizers
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        scnView.addGestureRecognizer(tapGesture)
        
        let panGesture = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePan(_:)))
        scnView.addGestureRecognizer(panGesture)
        
        return scnView
    }
    
    public func updateUIView(_ uiView: SCNView, context: Context) {
        // Handle level switch if needed
    }
    
    public func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    public class Coordinator: NSObject {
        let parent: GameSceneRepresentable
        
        init(_ parent: GameSceneRepresentable) {
            self.parent = parent
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = gesture.view else { return }
            let location = gesture.location(in: view)
            GameEngine.shared.throwPunch(at: location, viewSize: view.bounds.size)
        }
        
        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard let view = gesture.view else { return }
            let location = gesture.location(in: view)
            
            let normX = Float((location.x / view.bounds.width) * 2.0 - 1.0)
            let normY = Float(1.0 - (location.y / view.bounds.height) * 2.0)
            
            switch gesture.state {
            case .began, .changed:
                GameEngine.shared.updateAim(normalizedX: normX, normalizedY: normY)
                parent.onTouchAim(location)
            case .ended:
                GameEngine.shared.throwPunch(at: location, viewSize: view.bounds.size)
                parent.onTouchRelease(location)
            case .cancelled:
                parent.onTouchRelease(location)
            default:
                break
            }
        }
    }
}
