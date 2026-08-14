import SpriteKit

/// Main menu / title screen with animated snake demo and high score.
class MenuScene: SKScene {

    // MARK: - Palette (must match GameScene)
    private let green       = UIColor(red: 0.18, green: 0.80, blue: 0.30, alpha: 1)
    private let greenBright = UIColor(red: 0.30, green: 1.00, blue: 0.45, alpha: 1)
    private let bg          = UIColor(red: 0.05, green: 0.05, blue: 0.05, alpha: 1)

    // Demo snake animation
    private var demoNodes: [SKShapeNode] = []
    private var demoTimer: Timer?

    // Instructions overlay
    private var instructionsOverlay: SKNode?
    private var isShowingInstructions = false

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        backgroundColor = bg
        setupUI()
        setupDemoSnake()
    }

    override func willMove(from view: SKView) {
        demoTimer?.invalidate()
    }

    // MARK: - UI

    private func setupUI() {
        let cx = size.width / 2

        // ── Brand name (top) ──────────────────────────────────
        let brand = SKLabelNode(text: "LAZARUS")
        brand.fontName  = "Courier"
        brand.fontSize  = 11
        brand.fontColor = green.withAlphaComponent(0.45)
        brand.position  = CGPoint(x: cx, y: size.height - 42)
        brand.zPosition = 10
        addChild(brand)

        // ── "?" instructions button (top-right) ───────────────
        let helpBg = SKShapeNode(circleOfRadius: 14)
        helpBg.fillColor   = green.withAlphaComponent(0.12)
        helpBg.strokeColor = green.withAlphaComponent(0.55)
        helpBg.lineWidth   = 1.2
        helpBg.position    = CGPoint(x: size.width - 30, y: size.height - 42)
        helpBg.zPosition   = 15
        helpBg.name        = "helpBtn"
        addChild(helpBg)

        let helpLbl = SKLabelNode(text: "?")
        helpLbl.fontName             = "Courier-Bold"
        helpLbl.fontSize             = 16
        helpLbl.fontColor            = green
        helpLbl.verticalAlignmentMode = .center
        helpLbl.name                 = "helpBtn"
        helpBg.addChild(helpLbl)

        // ── Title ─────────────────────────────────────────────
        let title = SKLabelNode(text: "SNAKE")
        title.fontName  = "Courier-Bold"
        title.fontSize  = 58
        title.fontColor = green
        title.position  = CGPoint(x: cx, y: size.height * 0.72)
        title.zPosition = 10
        addChild(title)

        // Subtle shadow for depth
        let shadow = SKLabelNode(text: "SNAKE")
        shadow.fontName  = "Courier-Bold"
        shadow.fontSize  = 58
        shadow.fontColor = green.withAlphaComponent(0.15)
        shadow.position  = CGPoint(x: cx + 3, y: size.height * 0.72 - 3)
        shadow.zPosition = 9
        addChild(shadow)

        // Divider line
        let lineW: CGFloat = 160
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -lineW/2, y: 0))
        path.addLine(to: CGPoint(x: lineW/2, y: 0))
        let lineNode = SKShapeNode(path: path)
        lineNode.strokeColor = green.withAlphaComponent(0.35)
        lineNode.lineWidth = 1
        lineNode.position = CGPoint(x: cx, y: size.height * 0.655)
        lineNode.zPosition = 10
        addChild(lineNode)

        // ── High Score ────────────────────────────────────────
        let hs = UserDefaults.standard.integer(forKey: "highScore")
        let hsTitle = SKLabelNode(text: "HIGH SCORE")
        hsTitle.fontName  = "Courier"
        hsTitle.fontSize  = 12
        hsTitle.fontColor = UIColor(white: 0.4, alpha: 1)
        hsTitle.position  = CGPoint(x: cx, y: size.height * 0.605)
        hsTitle.zPosition = 10
        addChild(hsTitle)

        let hsValue = SKLabelNode(text: "\(hs)")
        hsValue.fontName  = "Courier-Bold"
        hsValue.fontSize  = 32
        hsValue.fontColor = hs > 0 ? .yellow : UIColor(white: 0.5, alpha: 1)
        hsValue.position  = CGPoint(x: cx, y: size.height * 0.556)
        hsValue.zPosition = 10
        addChild(hsValue)

        // ── TAP TO PLAY ───────────────────────────────────────
        let tapLbl = SKLabelNode(text: "TAP TO PLAY")
        tapLbl.fontName  = "Courier-Bold"
        tapLbl.fontSize  = 22
        tapLbl.fontColor = greenBright
        tapLbl.position  = CGPoint(x: cx, y: size.height * 0.20)
        tapLbl.zPosition = 10
        let blink = SKAction.repeatForever(
            SKAction.sequence([
                SKAction.fadeAlpha(to: 0.1, duration: 0.55),
                SKAction.fadeAlpha(to: 1.0, duration: 0.55)
            ])
        )
        tapLbl.run(blink)
        addChild(tapLbl)

        // ── Hint ─────────────────────────────────────────────
        let hint = SKLabelNode(text: "swipe  •  d-pad  •  ⌨️ keyboard (WASD / Arrows)")
        hint.fontName  = "Courier"
        hint.fontSize  = 10
        hint.fontColor = UIColor(white: 0.35, alpha: 1)
        hint.position  = CGPoint(x: cx, y: size.height * 0.13)
        hint.zPosition = 10
        addChild(hint)

        // ── Corner dots ───────────────────────────────────────
        let margin: CGFloat = 14
        for pos in [CGPoint(x: margin, y: margin),
                    CGPoint(x: size.width - margin, y: margin),
                    CGPoint(x: margin, y: size.height - margin),
                    CGPoint(x: size.width - margin, y: size.height - margin)] {
            let dot = SKShapeNode(circleOfRadius: 2.5)
            dot.fillColor   = green.withAlphaComponent(0.45)
            dot.strokeColor = .clear
            dot.position    = pos
            dot.zPosition   = 5
            addChild(dot)
        }
    }

    // MARK: - Animated Demo Snake

    /// Draws a static decorative snake body between the title and score.
    private func setupDemoSnake() {
        let cellSz: CGFloat = 14
        let startX = size.width / 2 - cellSz * 4.5
        let startY = size.height * 0.44

        var positions: [(CGFloat, CGFloat)] = []
        for col in 0...4 { positions.append((startX + CGFloat(col) * cellSz, startY)) }
        for col in stride(from: 4, through: 0, by: -1) { positions.append((startX + CGFloat(col) * cellSz, startY - cellSz)) }

        for (i, (x, y)) in positions.enumerated() {
            let node = SKShapeNode(rectOf: CGSize(width: cellSz - 1, height: cellSz - 1),
                                   cornerRadius: (cellSz - 1) * 0.28)
            node.position = CGPoint(x: x, y: y)
            node.fillColor = (i == 0) ? greenBright : green.withAlphaComponent(0.7)
            node.strokeColor = .clear
            node.zPosition = 4
            node.alpha = 0
            addChild(node)
            demoNodes.append(node)

            node.run(SKAction.sequence([
                SKAction.wait(forDuration: Double(i) * 0.06),
                SKAction.fadeAlpha(to: 1, duration: 0.15)
            ]))
        }

        let foodDot = SKShapeNode(circleOfRadius: (cellSz - 2) / 2)
        foodDot.fillColor = UIColor(red: 0.95, green: 0.20, blue: 0.20, alpha: 1)
        foodDot.strokeColor = .clear
        foodDot.position = CGPoint(x: startX + 5 * cellSz, y: startY - cellSz / 2)
        foodDot.zPosition = 4
        let pulse = SKAction.repeatForever(
            SKAction.sequence([SKAction.scale(to: 0.75, duration: 0.4),
                               SKAction.scale(to: 1.0, duration: 0.4)])
        )
        foodDot.run(pulse)
        addChild(foodDot)
    }

    // MARK: - Instructions Overlay

    private func showInstructions() {
        guard instructionsOverlay == nil else { return }
        isShowingInstructions = true
        SoundManager.shared.playTick()
        HapticManager.shared.tap()

        let overlay = SKNode()
        overlay.zPosition = 50
        overlay.name = "instructionsOverlay"

        // Dim background — tapping it closes the panel
        let dim = SKShapeNode(rect: CGRect(origin: .zero, size: size))
        dim.fillColor = UIColor.black.withAlphaComponent(0.72)
        dim.strokeColor = .clear
        dim.name = "closeInstructions"
        overlay.addChild(dim)

        // Card
        let cardW: CGFloat = min(size.width - 48, 300)
        let cardH: CGFloat = 320
        let card = SKShapeNode(rectOf: CGSize(width: cardW, height: cardH), cornerRadius: 16)
        card.fillColor = UIColor(red: 0.07, green: 0.09, blue: 0.07, alpha: 1)
        card.strokeColor = green
        card.lineWidth = 1.5
        card.position = CGPoint(x: size.width / 2, y: size.height / 2)
        card.zPosition = 1
        card.name = "instructionsCard"  // block touch-through
        overlay.addChild(card)

        // ── Title ─────────────────────────────────────────────
        let titleLbl = SKLabelNode(text: "HOW TO PLAY")
        titleLbl.fontName  = "Courier-Bold"
        titleLbl.fontSize  = 18
        titleLbl.fontColor = green
        titleLbl.verticalAlignmentMode = .center
        titleLbl.position = CGPoint(x: 0, y: cardH / 2 - 30)
        card.addChild(titleLbl)

        // Divider
        let divPath = CGMutablePath()
        divPath.move(to: CGPoint(x: -(cardW/2 - 20), y: 0))
        divPath.addLine(to: CGPoint(x: cardW/2 - 20, y: 0))
        let divider = SKShapeNode(path: divPath)
        divider.strokeColor = green.withAlphaComponent(0.25)
        divider.lineWidth = 1
        divider.position = CGPoint(x: 0, y: cardH / 2 - 48)
        card.addChild(divider)

        // ── Controls table ────────────────────────────────────
        let controls: [(String, String)] = [
            ("⬆️ Up / W / ▲",    "Move Up"),
            ("⬇️ Down / S / ▼",  "Move Down"),
            ("⬅️ Left / A / ◄",  "Move Left"),
            ("➡️ Right / D / ►", "Move Right"),
            ("⏸ Space / P",     "Pause / Resume")
        ]

        let startY: CGFloat = cardH / 2 - 78
        let rowH:   CGFloat = 38

        for (i, (gesture, action)) in controls.enumerated() {
            let y = startY - CGFloat(i) * rowH

            // Subtle row background (alternate)
            if i % 2 == 0 {
                let rowBg = SKShapeNode(rectOf: CGSize(width: cardW - 8, height: rowH - 4),
                                        cornerRadius: 4)
                rowBg.fillColor = green.withAlphaComponent(0.06)
                rowBg.strokeColor = .clear
                rowBg.position = CGPoint(x: 0, y: y + rowH / 2 - rowH / 2)
                card.addChild(rowBg)
            }

            // Gesture label (left-aligned)
            let gestureLbl = SKLabelNode(text: gesture)
            gestureLbl.fontName  = "Courier-Bold"
            gestureLbl.fontSize  = 12
            gestureLbl.fontColor = UIColor(white: 0.85, alpha: 1)
            gestureLbl.horizontalAlignmentMode = .left
            gestureLbl.verticalAlignmentMode   = .center
            gestureLbl.position = CGPoint(x: -(cardW / 2 - 16), y: y)
            card.addChild(gestureLbl)

            // Arrow separator
            let arrowLbl = SKLabelNode(text: "→")
            arrowLbl.fontName  = "Courier"
            arrowLbl.fontSize  = 12
            arrowLbl.fontColor = green.withAlphaComponent(0.55)
            arrowLbl.horizontalAlignmentMode = .center
            arrowLbl.verticalAlignmentMode   = .center
            arrowLbl.position = CGPoint(x: 10, y: y)
            card.addChild(arrowLbl)

            // Action label (right-aligned)
            let actionLbl = SKLabelNode(text: action)
            actionLbl.fontName  = "Courier"
            actionLbl.fontSize  = 13
            actionLbl.fontColor = green
            actionLbl.horizontalAlignmentMode = .right
            actionLbl.verticalAlignmentMode   = .center
            actionLbl.position = CGPoint(x: cardW / 2 - 16, y: y)
            card.addChild(actionLbl)
        }

        // ── Objective note ────────────────────────────────────
        let noteLbl = SKLabelNode(text: "Eat 🍎 to grow • Avoid walls & yourself")
        noteLbl.fontName  = "Courier"
        noteLbl.fontSize  = 10
        noteLbl.fontColor = UIColor(white: 0.4, alpha: 1)
        noteLbl.verticalAlignmentMode = .center
        noteLbl.position = CGPoint(x: 0, y: -(cardH / 2 - 42))
        card.addChild(noteLbl)

        // ── Close button ──────────────────────────────────────
        let closeBtn = SKShapeNode(rectOf: CGSize(width: 120, height: 34), cornerRadius: 8)
        closeBtn.fillColor   = green.withAlphaComponent(0.15)
        closeBtn.strokeColor = green
        closeBtn.lineWidth   = 1
        closeBtn.position    = CGPoint(x: 0, y: -(cardH / 2 - 18))
        closeBtn.name        = "closeInstructions"
        card.addChild(closeBtn)

        let closeLbl = SKLabelNode(text: "CLOSE")
        closeLbl.fontName             = "Courier-Bold"
        closeLbl.fontSize             = 14
        closeLbl.fontColor            = green
        closeLbl.verticalAlignmentMode = .center
        closeLbl.name                 = "closeInstructions"
        closeBtn.addChild(closeLbl)

        // Animate in
        overlay.alpha = 0
        card.setScale(0.85)
        addChild(overlay)
        instructionsOverlay = overlay

        overlay.run(SKAction.fadeAlpha(to: 1, duration: 0.2))
        card.run(SKAction.sequence([
            SKAction.scale(to: 1.04, duration: 0.18),
            SKAction.scale(to: 1.00, duration: 0.08)
        ]))
    }

    private func hideInstructions() {
        guard let overlay = instructionsOverlay else { return }
        SoundManager.shared.playTick()
        HapticManager.shared.tap()
        overlay.run(SKAction.sequence([
            SKAction.fadeAlpha(to: 0, duration: 0.15),
            SKAction.run { [weak self] in
                overlay.removeFromParent()
                self?.instructionsOverlay = nil
                self?.isShowingInstructions = false
            }
        ]))
    }

    // MARK: - Input

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc  = touch.location(in: self)
        let name = atPoint(loc).name ?? nodes(at: loc).compactMap { $0.name }.first

        switch name {
        case "helpBtn":
            showInstructions()

        case "closeInstructions":
            hideInstructions()

        case "instructionsCard":
            break   // Absorb taps on card body — don't start game

        default:
            // If instructions panel is open, any other tap closes it
            if isShowingInstructions {
                hideInstructions()
            } else {
                SoundManager.shared.playTick()
                HapticManager.shared.tap()
                let scene = GameScene(size: size)
                scene.scaleMode = .aspectFill
                view?.presentScene(scene, transition: .fade(withDuration: 0.35))
            }
        }
    }
}
