import Foundation

/// Represents a single cell position on the game grid.
struct GridPosition: Equatable, Hashable {
    var col: Int
    var row: Int
    
    static func random(cols: Int, rows: Int) -> GridPosition {
        GridPosition(col: Int.random(in: 0..<cols), row: Int.random(in: 0..<rows))
    }
}

/// The snake model: tracks all body segments and handles growth.
struct SnakeModel {
    
    /// All segments of the snake. Index 0 = head.
    var segments: [GridPosition]
    
    /// The current movement direction.
    var direction: Direction
    
    /// Whether the snake will grow on the next move (just ate food).
    var shouldGrow: Bool = false
    
    // MARK: - Init
    
    /// Creates a snake starting at the given head position, facing right, with `length` segments.
    init(head: GridPosition, length: Int = 3, direction: Direction = .right) {
        self.direction = direction
        // Build segments going left from head (tail is at the back)
        segments = (0..<length).map { i in
            GridPosition(col: head.col - i, row: head.row)
        }
    }
    
    // MARK: - Computed Properties
    
    var head: GridPosition { segments[0] }
    var tail: GridPosition { segments[segments.count - 1] }
    
    // MARK: - Movement
    
    /// Moves the snake one step in its current direction.
    /// Returns the new head position (used to check collisions before applying).
    mutating func move() {
        let newHead = nextHead()
        
        if shouldGrow {
            // Insert new head, keep tail (snake grows)
            segments.insert(newHead, at: 0)
            shouldGrow = false
        } else {
            // Insert new head, remove tail (snake slides)
            segments.insert(newHead, at: 0)
            segments.removeLast()
        }
    }
    
    /// Calculates what the next head position would be WITHOUT moving.
    func nextHead() -> GridPosition {
        var next = head
        switch direction {
        case .up:    next.row += 1
        case .down:  next.row -= 1
        case .left:  next.col -= 1
        case .right: next.col += 1
        }
        return next
    }
    
    // MARK: - Direction Change
    
    /// Updates direction only if the new direction is not directly opposite.
    mutating func turn(to newDirection: Direction) {
        guard newDirection != direction.opposite else { return }
        direction = newDirection
    }
    
    // MARK: - Collision Detection
    
    /// True if the snake's head overlaps any body segment (self-collision).
    func collidesWithSelf() -> Bool {
        let h = head
        // Skip index 0 (head itself), check rest of body
        return segments.dropFirst().contains(h)
    }
    
    /// True if the given position overlaps any segment of the snake.
    func contains(_ position: GridPosition) -> Bool {
        segments.contains(position)
    }
}
