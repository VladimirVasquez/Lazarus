import UIKit

/// Thin wrapper around UIImpactFeedbackGenerator for haptic feedback.
/// Falls back silently on devices without Taptic Engine.
final class HapticManager {
    
    static let shared = HapticManager()
    private init() {}
    
    private let light  = UIImpactFeedbackGenerator(style: .light)
    private let medium = UIImpactFeedbackGenerator(style: .medium)
    private let heavy  = UIImpactFeedbackGenerator(style: .heavy)
    private let notif  = UINotificationFeedbackGenerator()
    
    /// Light tap — menu button presses.
    func tap() {
        light.impactOccurred()
    }
    
    /// Medium pulse — eating food.
    func eat() {
        medium.impactOccurred(intensity: 0.7)
    }
    
    /// Heavy thud — snake dies.
    func die() {
        heavy.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.heavy.impactOccurred(intensity: 0.5)
        }
    }
    
    /// Success pattern — new high score.
    func success() {
        notif.notificationOccurred(.success)
    }
    
    /// Pre-warm generators (reduces first-use latency).
    func prepare() {
        light.prepare()
        medium.prepare()
        heavy.prepare()
        notif.prepare()
    }
}
