import SpriteKit

/// Game Over screen — shows score, high score, new record animation, and navigation buttons.
class GameOverScene: SKScene {

    private let score: Int
    private let highScore: Int
    private let isNewRecord: Bool

    private let green       = UIColor(red: 0.18, green: 0.80, blue: 0.30, alpha: 1)
    private let greenBright = UIColor(red: 0.30, green: 1.00, blue: 0.45, alpha: 1)
    private let bg          = UIColor(red: 0.05, green: 0.05, blue: 0.05, alpha: 1)
    private let red         = UIColor(red: 0.95, green: 0.20, blue: 0.20, alpha: 1)

    // MARK: - Init

    init(size: CGSize, score: Int, highScore: Int) {
        self.score       = score
        self.highScore   = highScore
        self.isNewRecord = score > 0 && score == highScore
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        backgroundColor = bg
        setupUI()
        if isNewRecord {
            SoundManager.shared.playNewRecord()
            HapticManager.shared.success()
        }
    }

    // MARK: - UI

    private func setupUI() {
        let cx = size.width / 2

        // All nodes start invisible — staggered fade-in for polish
        var delay: TimeInterval = 0.1
        func next(_ d: TimeInterval = 0.12) -> TimeInterval {
            let v = delay; delay += d; return v
        }

        // ── GAME OVER ─────────────────────────────────────────
        let goLbl = makeLabel("GAME OVER",
                               font: "Courier-Bold", size: 40,
                               color: red,
                               pos: CGPoint(x: cx, y: size.height * 0.74))
        shakeAndFadeIn(goLbl, delay: next(0.18))

        // ── Score section ─────────────────────────────────────
        let scoreTitleLbl = makeLabel("YOUR SCORE",
                                       font: "Courier", size: 12,
                                       color: UIColor(white: 0.4, alpha: 1),
                                       pos: CGPoint(x: cx, y: size.height * 0.61))
        fadeIn(scoreTitleLbl, delay: next())

        let scoreValueLbl = makeLabel("\(score)",
                                       font: "Courier-Bold", size: 58,
                                       color: green,
                                       pos: CGPoint(x: cx, y: size.height * 0.527))
        fadeIn(scoreValueLbl, delay: next(0.1))

        // ── Best / New Record ─────────────────────────────────
        if isNewRecord {
            let starLbl = makeLabel("★  NEW RECORD  ★",
                                     font: "Courier-Bold", size: 15,
                                     color: .yellow,
                                     pos: CGPoint(x: cx, y: size.height * 0.44))
            let pulse = SKAction.repeatForever(
                SKAction.sequence([
                    SKAction.fadeAlpha(to: 1.0, duration: 0.35),
                    SKAction.fadeAlpha(to: 0.25, duration: 0.35)
                ])
            )
            starLbl.run(pulse)
            fadeIn(starLbl, delay: next())
        } else {
            let bestLbl = makeLabel("BEST: \(highScore)",
                                     font: "Courier", size: 15,
                                     color: UIColor(white: 0.38, alpha: 1),
                                     pos: CGPoint(x: cx, y: size.height * 0.44))
            fadeIn(bestLbl, delay: next())
        }

        // ── Divider ───────────────────────────────────────────
        let divider = SKShapeNode()
        let p = CGMutablePath()
        let dw: CGFloat = 180
        p.move(to: CGPoint(x: cx - dw/2, y: size.height * 0.38))
        p.addLine(to: CGPoint(x: cx + dw/2, y: size.height * 0.38))
        divider.path = p
        divider.strokeColor = green.withAlphaComponent(0.25)
        divider.lineWidth = 1
        divider.zPosition = 10
        divider.alpha = 0
        addChild(divider)
        divider.run(SKAction.sequence([SKAction.wait(forDuration: next()),
                                        SKAction.fadeAlpha(to: 1, duration: 0.2)]))

        // ── Buttons ───────────────────────────────────────────
        let playBtn = addButton(text: "▶  PLAY AGAIN",
                                 pos: CGPoint(x: cx, y: size.height * 0.27),
                                 name: "playAgain", primary: true)
        fadeIn(playBtn, delay: next())

        let menuBtn = addButton(text: "MENU",
                                 pos: CGPoint(x: cx, y: size.height * 0.17),
                                 name: "menu", primary: false)
        fadeIn(menuBtn, delay: next())
    }

    // MARK: - Node Helpers

    @discardableResult
    private func makeLabel(_ text: String, font: String, size: CGFloat,
                            color: UIColor, pos: CGPoint) -> SKLabelNode {
        let lbl = SKLabelNode(text: text)
        lbl.fontName = font
        lbl.fontSize = size
        lbl.fontColor = color
        lbl.position = pos
        lbl.horizontalAlignmentMode = .center
        lbl.zPosition = 10
        lbl.alpha = 0
        addChild(lbl)
        return lbl
    }

    @discardableResult
    private func addButton(text: String, pos: CGPoint,
                            name: String, primary: Bool) -> SKNode {
        let bg = SKShapeNode(rectOf: CGSize(width: 190, height: 44), cornerRadius: 10)
        bg.fillColor   = primary ? green.withAlphaComponent(0.15) : .clear
        bg.strokeColor = primary ? green : UIColor(white: 0.28, alpha: 1)
        bg.lineWidth   = 1.5
        bg.position    = pos
        bg.name        = name
        bg.zPosition   = 10
        bg.alpha       = 0
        addChild(bg)

        let lbl = SKLabelNode(text: text)
        lbl.fontName             = "Courier-Bold"
        lbl.fontSize             = primary ? 20 : 16
        lbl.fontColor            = primary ? green : UIColor(white: 0.45, alpha: 1)
        lbl.verticalAlignmentMode = .center
        lbl.name                 = name
        bg.addChild(lbl)
        return bg
    }

    // MARK: - Animation Helpers

    private func fadeIn(_ node: SKNode, delay: TimeInterval) {
        node.run(SKAction.sequence([
            SKAction.wait(forDuration: delay),
            SKAction.fadeAlpha(to: 1, duration: 0.2)
        ]))
    }

    private func shakeAndFadeIn(_ node: SKNode, delay: TimeInterval) {
        node.run(SKAction.sequence([
            SKAction.wait(forDuration: delay),
            SKAction.fadeAlpha(to: 1, duration: 0.1),
            SKAction.group([
                SKAction.sequence([
                    SKAction.moveBy(x:  6, y: 0, duration: 0.04),
                    SKAction.moveBy(x: -12, y: 0, duration: 0.04),
                    SKAction.moveBy(x:  12, y: 0, duration: 0.04),
                    SKAction.moveBy(x: -6, y: 0, duration: 0.04)
                ])
            ])
        ]))
    }

    // MARK: - Input

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        let name = atPoint(loc).name ?? nodes(at: loc).compactMap { $0.name }.first

        switch name {
        case "playAgain":
            SoundManager.shared.playTick()
            HapticManager.shared.tap()
            let scene = GameScene(size: size)
            scene.scaleMode = .aspectFill
            view?.presentScene(scene, transition: .fade(withDuration: 0.3))

        case "menu":
            SoundManager.shared.playTick()
            HapticManager.shared.tap()
            let scene = MenuScene(size: size)
            scene.scaleMode = .aspectFill
            view?.presentScene(scene, transition: .fade(withDuration: 0.4))

        default:
            break
        }
    }

    // MARK: - Keyboard Input (Mac Simulator)

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        for press in presses {
            guard let key = press.key else { continue }
            switch key.keyCode {
            case .keyboardSpacebar, .keyboardReturnOrEnter, .keyboardUpArrow, .keyboardW:
                SoundManager.shared.playTick()
                HapticManager.shared.tap()
                let scene = GameScene(size: size)
                scene.scaleMode = .aspectFill
                view?.presentScene(scene, transition: .fade(withDuration: 0.3))
            case .keyboardEscape, .keyboardM:
                SoundManager.shared.playTick()
                HapticManager.shared.tap()
                let scene = MenuScene(size: size)
                scene.scaleMode = .aspectFill
                view?.presentScene(scene, transition: .fade(withDuration: 0.4))
            default:
                break
            }
        }
        super.pressesBegan(presses, with: event)
    }
}
