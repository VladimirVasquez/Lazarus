import Foundation

/// The four possible movement directions for the snake.
enum Direction: CaseIterable {
    case up, down, left, right
    
    /// The direction directly opposite to this one (forbidden U-turn).
    var opposite: Direction {
        switch self {
        case .up:    return .down
        case .down:  return .up
        case .left:  return .right
        case .right: return .left
        }
    }
}
