import UIKit

public final class HapticFeedbackManager {
    public static let shared = HapticFeedbackManager()
    
    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private let notification = UINotificationFeedbackGenerator()
    
    private init() {
        prepareAll()
    }
    
    public func prepareAll() {
        guard GameState.shared.hapticsEnabled else { return }
        lightImpact.prepare()
        mediumImpact.prepare()
        heavyImpact.prepare()
        rigidImpact.prepare()
        notification.prepare()
    }
    
    public func punchLaunch() {
        guard GameState.shared.hapticsEnabled else { return }
        lightImpact.impactOccurred(intensity: 0.7)
    }
    
    public func punchImpact(strength: Float = 1.0) {
        guard GameState.shared.hapticsEnabled else { return }
        if strength > 1.3 {
            heavyImpact.impactOccurred(intensity: 1.0)
        } else {
            rigidImpact.impactOccurred(intensity: 0.85)
        }
    }
    
    public func explosionImpact() {
        guard GameState.shared.hapticsEnabled else { return }
        heavyImpact.impactOccurred(intensity: 1.0)
    }
    
    public func levelSuccess() {
        guard GameState.shared.hapticsEnabled else { return }
        notification.notificationOccurred(.success)
    }
    
    public func buttonTap() {
        guard GameState.shared.hapticsEnabled else { return }
        lightImpact.impactOccurred(intensity: 0.5)
    }
}
