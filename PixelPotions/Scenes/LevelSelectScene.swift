import SpriteKit

class StartScene: SKScene {

    var onStart: (() -> Void)?

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.07, blue: 0.18, alpha: 1)
        addStarfield()
        buildUI()
    }

    private func buildUI() {
        // Title
        let title = SKLabelNode(fontNamed: "Courier-Bold")
        title.text = "Pixel Potions"
        title.fontSize = 32
        title.fontColor = SKColor(red: 0.72, green: 0.47, blue: 0.94, alpha: 1)
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.65)
        title.zPosition = 10
        addChild(title)

        let sub = SKLabelNode(fontNamed: "Courier")
        sub.text = "Sort the potions by color!"
        sub.fontSize = 14
        sub.fontColor = SKColor(white: 0.7, alpha: 1)
        sub.position = CGPoint(x: size.width / 2, y: size.height * 0.65 - 36)
        sub.zPosition = 10
        addChild(sub)

        // Start button
        let btnBg = SKShapeNode(rect: CGRect(x: -70, y: -22, width: 140, height: 44), cornerRadius: 10)
        btnBg.fillColor = SKColor(red: 0.61, green: 0.32, blue: 0.88, alpha: 1)
        btnBg.strokeColor = .clear
        btnBg.name = "startBtn"
        btnBg.position = CGPoint(x: size.width / 2, y: size.height * 0.38)
        btnBg.zPosition = 10
        addChild(btnBg)

        let btnLabel = SKLabelNode(fontNamed: "Courier-Bold")
        btnLabel.text = "START"
        btnLabel.fontSize = 18
        btnLabel.fontColor = .white
        btnLabel.verticalAlignmentMode = .center
        btnLabel.name = "startBtn"
        btnLabel.zPosition = 11
        btnBg.addChild(btnLabel)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let point = touch.location(in: self)
        if nodes(at: point).contains(where: { $0.name == "startBtn" }) {
            onStart?()
        }
    }

    private func addStarfield() {
        for _ in 0..<50 {
            let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 0.5...1.5))
            star.fillColor = SKColor(white: 1, alpha: CGFloat.random(in: 0.3...0.8))
            star.strokeColor = .clear
            star.position = CGPoint(x: CGFloat.random(in: 0...size.width),
                                    y: CGFloat.random(in: 0...size.height))
            star.zPosition = -1
            addChild(star)
            let twinkle = SKAction.sequence([
                .fadeAlpha(to: 0.1, duration: Double.random(in: 0.8...2.0)),
                .fadeAlpha(to: CGFloat.random(in: 0.5...0.9), duration: Double.random(in: 0.8...2.0)),
            ])
            star.run(.repeatForever(twinkle))
        }
    }
}
