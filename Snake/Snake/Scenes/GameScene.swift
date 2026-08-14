import SpriteKit
import UIKit

// MARK: - Constants

private enum C {
    static let gridCols    = 20
    static let gridRows    = 20
    static let cellPadding: CGFloat = 1.0

    static let initialSpeed: TimeInterval = 0.18
    static let speedIncrement: TimeInterval = 0.004
    static let maxSpeed: TimeInterval = 0.06

    // Palette — Nokia-inspired dark
    static let bg          = UIColor(red: 0.05, green: 0.05, blue: 0.05, alpha: 1)
    static let green       = UIColor(red: 0.18, green: 0.80, blue: 0.30, alpha: 1)
    static let greenBright = UIColor(red: 0.30, green: 1.00, blue: 0.45, alpha: 1)
    static let red         = UIColor(red: 0.95, green: 0.20, blue: 0.20, alpha: 1)
    static let gridLine    = UIColor(white: 0.12, alpha: 1.0)
    static let hudDim      = UIColor(white: 0.45, alpha: 1.0)
}

// MARK: - GameScene

class GameScene: SKScene {

    // MARK: - Model
    private var snake: SnakeModel!
    private var food: GridPosition!

    // MARK: - State
    private var score: Int = 0
    private var highScore: Int = 0
    private var tickInterval: TimeInterval = C.initialSpeed
    private var timeSinceLastTick: TimeInterval = 0
    private var gameState: GameState = .countdown
    private var pendingDirection: Direction?
    private var countdownValue: Int = 3

    private enum GameState { case countdown, playing, paused, dead }

    // MARK: - Layout
    private var cellSize: CGFloat = 0
    private var gridOrigin: CGPoint = .zero

    // MARK: - Nodes
    private var snakeNodes:      [SKShapeNode] = []
    private var foodNode:         SKShapeNode!
    private var scoreLabel:       SKLabelNode!
    private var highScoreLabel:   SKLabelNode!
    private var pauseButton:      SKNode!
    private var countdownLabel:   SKLabelNode!
    private var pauseOverlay:     SKNode?

    // Stored so willMove can remove only our recognizers, not SwiftUI's
    private var swipeRecognizers: [UISwipeGestureRecognizer] = []

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        highScore = UserDefaults.standard.integer(forKey: "highScore")
        HapticManager.shared.prepare()
        setupBackground()
        setupLayout()
        setupHUD()
        setupPauseButton()
        setupFood()
        setupSwipeGestures()
        startNewGame()
    }

    override func willMove(from view: SKView) {
        // Only remove our own gesture recognizers — not ones added by SwiftUI
        swipeRecognizers.forEach { view.removeGestureRecognizer($0) }
        swipeRecognizers.removeAll()
    }

    // MARK: - Setup

    private func setupBackground() {
        backgroundColor = C.bg
    }

    private func setupLayout() {
        let hudH: CGFloat = 64
        let dpadH: CGFloat = 110  // Space reserved for on-screen D-Pad buttons
        let margin: CGFloat = 12
        let available = CGSize(width: size.width - margin * 2,
                               height: size.height - hudH - dpadH - margin * 2)
        let cW = available.width  / CGFloat(C.gridCols)
        let cH = available.height / CGFloat(C.gridRows)
        cellSize = min(cW, cH)

        let gridW = cellSize * CGFloat(C.gridCols)
        let gridH = cellSize * CGFloat(C.gridRows)
        gridOrigin = CGPoint(x: (size.width - gridW) / 2, y: dpadH + margin)

        drawBorderAndGrid(gridW: gridW, gridH: gridH)
        setupDPad(gridW: gridW, dpadH: dpadH)
    }

    private func drawBorderAndGrid(gridW: CGFloat, gridH: CGFloat) {
        // Outer glow border
        let glowBorder = SKShapeNode(rect: CGRect(origin: CGPoint(x: gridOrigin.x - 2,
                                                                   y: gridOrigin.y - 2),
                                                   size: CGSize(width: gridW + 4, height: gridH + 4)),
                                     cornerRadius: 5)
        glowBorder.strokeColor = C.green.withAlphaComponent(0.3)
        glowBorder.lineWidth = 3
        glowBorder.fillColor = .clear
        glowBorder.zPosition = 0.3
        addChild(glowBorder)

        // Sharp border
        let border = SKShapeNode(rect: CGRect(origin: gridOrigin,
                                              size: CGSize(width: gridW, height: gridH)),
                                 cornerRadius: 3)
        border.strokeColor = C.green
        border.lineWidth = 1.5
        border.fillColor = .clear
        border.zPosition = 1
        addChild(border)

        // Grid lines
        let path = CGMutablePath()
        for col in 1..<C.gridCols {
            let x = gridOrigin.x + CGFloat(col) * cellSize
            path.move(to: CGPoint(x: x, y: gridOrigin.y))
            path.addLine(to: CGPoint(x: x, y: gridOrigin.y + CGFloat(C.gridRows) * cellSize))
        }
        for row in 1..<C.gridRows {
            let y = gridOrigin.y + CGFloat(row) * cellSize
            path.move(to: CGPoint(x: gridOrigin.x, y: y))
            path.addLine(to: CGPoint(x: gridOrigin.x + gridW, y: y))
        }
        let lines = SKShapeNode(path: path)
        lines.strokeColor = C.gridLine
        lines.lineWidth = 0.4
        lines.zPosition = 0.5
        addChild(lines)
    }

    // MARK: - On-screen D-Pad Controls
    private func setupDPad(gridW: CGFloat, dpadH: CGFloat) {
        let cx = size.width / 2
        let cy = dpadH / 2 + 5
        let btnSize = CGSize(width: 44, height: 34)
        let offset: CGFloat = 36

        let buttons: [(String, String, CGPoint)] = [
            ("▲", "btnUp",    CGPoint(x: cx,          y: cy + offset)),
            ("▼", "btnDown",  CGPoint(x: cx,          y: cy - offset)),
            ("◄", "btnLeft",  CGPoint(x: cx - offset * 1.3, y: cy)),
            ("►", "btnRight", CGPoint(x: cx + offset * 1.3, y: cy))
        ]

        for (symbol, name, pos) in buttons {
            let bg = SKShapeNode(rectOf: btnSize, cornerRadius: 6)
            bg.fillColor   = C.green.withAlphaComponent(0.18)
            bg.strokeColor = C.green
            bg.lineWidth   = 1.2
            bg.position    = pos
            bg.name        = name
            bg.zPosition   = 20
            addChild(bg)

            let label = SKLabelNode(text: symbol)
            label.fontName             = "Courier-Bold"
            label.fontSize             = 18
            label.fontColor            = C.greenBright
            label.verticalAlignmentMode = .center
            label.name                 = name
            label.zPosition            = 21
            bg.addChild(label)
        }
    }

    private func setupHUD() {
        let topY = size.height - 34

        scoreLabel = SKLabelNode(text: "SCORE: 0")
        scoreLabel.fontName = "Courier-Bold"
        scoreLabel.fontSize = 17
        scoreLabel.fontColor = C.green
        scoreLabel.horizontalAlignmentMode = .left
        scoreLabel.position = CGPoint(x: gridOrigin.x, y: topY)
        scoreLabel.zPosition = 20
        addChild(scoreLabel)

        highScoreLabel = SKLabelNode(text: "BEST: \(highScore)")
        highScoreLabel.fontName = "Courier-Bold"
        highScoreLabel.fontSize = 17
        highScoreLabel.fontColor = C.hudDim
        highScoreLabel.horizontalAlignmentMode = .right
        highScoreLabel.position = CGPoint(x: gridOrigin.x + cellSize * CGFloat(C.gridCols), y: topY)
        highScoreLabel.zPosition = 20
        addChild(highScoreLabel)
    }

    private func setupPauseButton() {
        pauseButton = SKNode()
        pauseButton.position = CGPoint(x: size.width / 2, y: size.height - 34)
        pauseButton.zPosition = 20
        pauseButton.name = "pauseBtn"

        let icon = SKLabelNode(text: "⏸")
        icon.fontSize = 18
        icon.verticalAlignmentMode = .center
        icon.name = "pauseBtn"
        pauseButton.addChild(icon)
        addChild(pauseButton)
    }

    private func setupFood() {
        foodNode = SKShapeNode(rectOf: CGSize(width: cellSize - C.cellPadding * 3,
                                              height: cellSize - C.cellPadding * 3),
                               cornerRadius: (cellSize - 2) * 0.35)
        foodNode.fillColor = C.red
        foodNode.strokeColor = .clear
        foodNode.zPosition = 5
        let pulse = SKAction.repeatForever(
            SKAction.sequence([
                SKAction.scale(to: 0.82, duration: 0.45),
                SKAction.scale(to: 1.00, duration: 0.45)
            ])
        )
        foodNode.run(pulse)
        addChild(foodNode)
    }

    private func setupSwipeGestures() {
        guard let view = view else { return }
        for dir: (UISwipeGestureRecognizer.Direction, String) in [
            (.up,    "swipeUp"),
            (.down,  "swipeDown"),
            (.left,  "swipeLeft"),
            (.right, "swipeRight")
        ] {
            let g = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
            g.direction = dir.0
            g.name = dir.1
            view.addGestureRecognizer(g)
            swipeRecognizers.append(g)
        }
    }

    // MARK: - Game Control

    private func startNewGame() {
        score = 0
        tickInterval = C.initialSpeed
        timeSinceLastTick = 0
        pendingDirection = nil
        gameState = .countdown
        countdownValue = 3

        snakeNodes.forEach { $0.removeFromParent() }
        snakeNodes.removeAll()

        let head = GridPosition(col: C.gridCols / 2, row: C.gridRows / 2)
        snake = SnakeModel(head: head, length: 3, direction: .right)

        repositionFood()
        rebuildSnakeNodes()
        updateHUD()

        // Countdown overlay
        showCountdown()
    }

    // MARK: - Countdown

    private func showCountdown() {
        countdownLabel?.removeFromParent()

        countdownLabel = SKLabelNode(text: "\(countdownValue)")
        countdownLabel.fontName = "Courier-Bold"
        countdownLabel.fontSize = 80
        countdownLabel.fontColor = C.green
        countdownLabel.position = CGPoint(x: size.width / 2, y: size.height / 2)
        countdownLabel.zPosition = 30
        countdownLabel.alpha = 0
        addChild(countdownLabel)

        let fadeIn   = SKAction.fadeAlpha(to: 1.0, duration: 0.15)
        let scaleUp  = SKAction.scale(to: 1.3, duration: 0.3)
        let scaleDown = SKAction.scale(to: 0.8, duration: 0.3)
        let fadeOut  = SKAction.fadeAlpha(to: 0.0, duration: 0.25)
        let tick     = SKAction.run { [weak self] in
            guard let self = self else { return }
            self.countdownValue -= 1
            if self.countdownValue > 0 {
                self.countdownLabel.text = "\(self.countdownValue)"
                SoundManager.shared.playTick()
                HapticManager.shared.tap()
            } else {
                self.countdownLabel.text = "GO!"
                self.countdownLabel.fontColor = C.greenBright
                SoundManager.shared.playTick()
            }
        }
        let wait = SKAction.wait(forDuration: 0.7)
        let start = SKAction.run { [weak self] in
            self?.countdownLabel.removeFromParent()
            self?.gameState = .playing
        }

        countdownLabel.run(SKAction.group([
            SKAction.sequence([fadeIn, wait,
                               SKAction.run { SoundManager.shared.playTick() },
                               wait,
                               tick, wait,
                               tick, wait,
                               tick,
                               SKAction.wait(forDuration: 0.3),
                               fadeOut,
                               start]),
            SKAction.repeatForever(SKAction.sequence([scaleUp, scaleDown]))
        ]))
    }

    // MARK: - Pause

    private func togglePause() {
        SoundManager.shared.playTick()
        HapticManager.shared.tap()

        if gameState == .playing {
            gameState = .paused
            showPauseOverlay()
        } else if gameState == .paused {
            hidePauseOverlay { [weak self] in
                self?.gameState = .playing
            }
        }
    }

    private func showPauseOverlay() {
        let overlay = SKNode()
        overlay.zPosition = 50
        overlay.name = "pauseOverlay"

        // Dimming background
        let dim = SKShapeNode(rect: CGRect(origin: .zero, size: size))
        dim.fillColor = UIColor.black.withAlphaComponent(0.65)
        dim.strokeColor = .clear
        dim.zPosition = 0
        overlay.addChild(dim)

        // Card
        let cardW: CGFloat = 220, cardH: CGFloat = 160
        let card = SKShapeNode(rectOf: CGSize(width: cardW, height: cardH), cornerRadius: 16)
        card.fillColor = UIColor(white: 0.1, alpha: 1)
        card.strokeColor = C.green
        card.lineWidth = 1.5
        card.position = CGPoint(x: size.width / 2, y: size.height / 2)
        card.zPosition = 1
        overlay.addChild(card)

        let pausedLbl = SKLabelNode(text: "PAUSED")
        pausedLbl.fontName = "Courier-Bold"
        pausedLbl.fontSize = 26
        pausedLbl.fontColor = C.green
        pausedLbl.position = CGPoint(x: 0, y: 30)
        pausedLbl.verticalAlignmentMode = .center
        card.addChild(pausedLbl)

        // Resume button
        addOverlayButton(to: card, text: "▶  RESUME",
                         position: CGPoint(x: 0, y: -22), name: "resumeBtn")

        // Menu button  
        addOverlayButton(to: card, text: "MENU",
                         position: CGPoint(x: 0, y: -62), name: "menuFromPause",
                         primary: false)

        overlay.alpha = 0
        addChild(overlay)
        pauseOverlay = overlay
        overlay.run(SKAction.fadeAlpha(to: 1, duration: 0.2))
    }

    private func addOverlayButton(to parent: SKNode, text: String,
                                   position: CGPoint, name: String, primary: Bool = true) {
        let bg = SKShapeNode(rectOf: CGSize(width: 170, height: 36), cornerRadius: 8)
        bg.fillColor = primary ? C.green.withAlphaComponent(0.15) : .clear
        bg.strokeColor = primary ? C.green : UIColor(white: 0.3, alpha: 1)
        bg.lineWidth = 1
        bg.position = position
        bg.name = name
        parent.addChild(bg)

        let lbl = SKLabelNode(text: text)
        lbl.fontName = "Courier-Bold"
        lbl.fontSize = primary ? 17 : 14
        lbl.fontColor = primary ? C.green : C.hudDim
        lbl.verticalAlignmentMode = .center
        lbl.name = name
        bg.addChild(lbl)
    }

    private func hidePauseOverlay(completion: (() -> Void)? = nil) {
        pauseOverlay?.run(SKAction.sequence([
            SKAction.fadeAlpha(to: 0, duration: 0.15),
            SKAction.run { [weak self] in
                self?.pauseOverlay?.removeFromParent()
                self?.pauseOverlay = nil
                completion?()
            }
        ]))
    }

    // MARK: - Game Loop

    // Track last update time for accurate delta timing
    private var lastUpdateTime: TimeInterval = 0

    override func update(_ currentTime: TimeInterval) {
        guard gameState == .playing else {
            lastUpdateTime = 0  // Reset when not playing so first tick is clean
            return
        }

        // First frame after resuming — seed lastUpdateTime without ticking
        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
            return
        }

        let delta = currentTime - lastUpdateTime
        lastUpdateTime = currentTime
        timeSinceLastTick += delta
        guard timeSinceLastTick >= tickInterval else { return }
        timeSinceLastTick = 0
        tick()
    }

    private func tick() {
        if let dir = pendingDirection {
            snake.turn(to: dir)
            pendingDirection = nil
        }

        let nextHead = snake.nextHead()

        // Wall collision
        if nextHead.col < 0 || nextHead.col >= C.gridCols ||
           nextHead.row < 0 || nextHead.row >= C.gridRows {
            triggerGameOver(); return
        }

        // Self collision (ignore tail which moves away)
        if snake.segments.dropLast().contains(nextHead) {
            triggerGameOver(); return
        }

        let ateFood = (nextHead == food)
        if ateFood { snake.shouldGrow = true }
        snake.move()

        if ateFood {
            score += 10
            let isNewRecord = score > highScore
            if isNewRecord {
                highScore = score
                UserDefaults.standard.set(highScore, forKey: "highScore")
                highScoreLabel.fontColor = .yellow
            }
            tickInterval = max(C.maxSpeed, tickInterval - C.speedIncrement)
            repositionFood()
            spawnFloatingScore(at: scenePos(for: nextHead))
            SoundManager.shared.playEat()
            HapticManager.shared.eat()
            updateHUD()
            if isNewRecord {
                SoundManager.shared.playNewRecord()
                HapticManager.shared.success()
            }
        }

        rebuildSnakeNodes()
    }

    // MARK: - Rendering

    private func scenePos(for grid: GridPosition) -> CGPoint {
        CGPoint(
            x: gridOrigin.x + CGFloat(grid.col) * cellSize + cellSize / 2,
            y: gridOrigin.y + CGFloat(grid.row) * cellSize + cellSize / 2
        )
    }

    private func rebuildSnakeNodes() {
        snakeNodes.forEach { $0.removeFromParent() }
        snakeNodes.removeAll()

        let inset = C.cellPadding
        let sz = CGSize(width: cellSize - inset * 2, height: cellSize - inset * 2)

        for (i, seg) in snake.segments.enumerated() {
            let node = SKShapeNode(rectOf: sz, cornerRadius: sz.width * 0.28)
            node.position = scenePos(for: seg)
            node.fillColor = (i == 0) ? C.greenBright : C.green
            node.strokeColor = .clear
            node.zPosition = 3

            // Head glow
            if i == 0 {
                node.glowWidth = 2
            }
            addChild(node)
            snakeNodes.append(node)
        }
    }

    private func repositionFood() {
        var candidate: GridPosition
        repeat {
            candidate = GridPosition.random(cols: C.gridCols, rows: C.gridRows)
        } while snake.contains(candidate)
        food = candidate
        foodNode.position = scenePos(for: food)
    }

    /// Floating "+10" text animation at a scene position.
    private func spawnFloatingScore(at pos: CGPoint) {
        let lbl = SKLabelNode(text: "+10")
        lbl.fontName = "Courier-Bold"
        lbl.fontSize = 14
        lbl.fontColor = C.greenBright
        lbl.position = pos
        lbl.zPosition = 10
        lbl.alpha = 1
        addChild(lbl)

        lbl.run(SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: 0, y: 28, duration: 0.55),
                SKAction.fadeAlpha(to: 0, duration: 0.55)
            ]),
            SKAction.removeFromParent()
        ]))
    }

    private func updateHUD() {
        scoreLabel.text     = "SCORE: \(score)"
        highScoreLabel.text = "BEST: \(highScore)"
    }

    // MARK: - Game Over

    private func triggerGameOver() {
        gameState = .dead
        SoundManager.shared.playDie()
        HapticManager.shared.die()

        // Flash snake red
        snakeNodes.forEach { node in
            node.run(SKAction.sequence([
                SKAction.colorize(with: .red, colorBlendFactor: 1, duration: 0.05),
                SKAction.wait(forDuration: 0.1),
                SKAction.colorize(with: C.green, colorBlendFactor: 1, duration: 0.05),
                SKAction.wait(forDuration: 0.1),
                SKAction.colorize(with: .red, colorBlendFactor: 1, duration: 0.05)
            ]))
        }

        run(SKAction.sequence([
            SKAction.wait(forDuration: 0.5),
            SKAction.run { [weak self] in
                guard let self = self else { return }
                let scene = GameOverScene(size: self.size,
                                          score: self.score,
                                          highScore: self.highScore)
                scene.scaleMode = .aspectFill
                self.view?.presentScene(scene, transition: .fade(withDuration: 0.4))
            }
        ]))
    }

    // MARK: - Input

    @objc private func handleSwipe(_ g: UISwipeGestureRecognizer) {
        guard gameState == .playing else { return }
        switch g.direction {
        case .up:    pendingDirection = .up
        case .down:  pendingDirection = .down
        case .left:  pendingDirection = .left
        case .right: pendingDirection = .right
        default:     break
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        let name = atPoint(loc).name ?? nodes(at: loc).compactMap { $0.name }.first

        switch name {
        case "btnUp":
            guard gameState == .playing else { return }
            pendingDirection = .up
            SoundManager.shared.playTick()
            HapticManager.shared.tap()

        case "btnDown":
            guard gameState == .playing else { return }
            pendingDirection = .down
            SoundManager.shared.playTick()
            HapticManager.shared.tap()

        case "btnLeft":
            guard gameState == .playing else { return }
            pendingDirection = .left
            SoundManager.shared.playTick()
            HapticManager.shared.tap()

        case "btnRight":
            guard gameState == .playing else { return }
            pendingDirection = .right
            SoundManager.shared.playTick()
            HapticManager.shared.tap()

        case "pauseBtn":
            guard gameState == .playing || gameState == .paused else { return }
            togglePause()

        case "resumeBtn":
            togglePause()

        case "menuFromPause":
            SoundManager.shared.playTick()
            HapticManager.shared.tap()
            let menu = MenuScene(size: size)
            menu.scaleMode = .aspectFill
            view?.presentScene(menu, transition: .fade(withDuration: 0.4))

        default:
            break
        }
    }

    // MARK: - Keyboard Input (Mac Simulator / Hardware Keyboard)

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        for press in presses {
            guard let key = press.key else { continue }
            switch key.keyCode {
            case .keyboardUpArrow, .keyboardW:
                if gameState == .playing {
                    pendingDirection = .up
                    SoundManager.shared.playTick()
                    HapticManager.shared.tap()
                }
            case .keyboardDownArrow, .keyboardS:
                if gameState == .playing {
                    pendingDirection = .down
                    SoundManager.shared.playTick()
                    HapticManager.shared.tap()
                }
            case .keyboardLeftArrow, .keyboardA:
                if gameState == .playing {
                    pendingDirection = .left
                    SoundManager.shared.playTick()
                    HapticManager.shared.tap()
                }
            case .keyboardRightArrow, .keyboardD:
                if gameState == .playing {
                    pendingDirection = .right
                    SoundManager.shared.playTick()
                    HapticManager.shared.tap()
                }
            case .keyboardSpacebar, .keyboardP:
                if gameState == .playing || gameState == .paused {
                    togglePause()
                }
            case .keyboardEscape:
                if gameState == .paused {
                    let menu = MenuScene(size: size)
                    menu.scaleMode = .aspectFill
                    view?.presentScene(menu, transition: .fade(withDuration: 0.4))
                }
            default:
                break
            }
        }
        super.pressesBegan(presses, with: event)
    }
}
