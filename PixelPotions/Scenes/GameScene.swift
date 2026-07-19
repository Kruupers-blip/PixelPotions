import SpriteKit

class GameScene: SKScene {

    // MARK: - State
    var gameState: GameState! {
        didSet { layoutBottles() }
    }

    private var bottleNodes: [Int: BottleNode] = [:]
    private var titleLabel: SKLabelNode!
    private var movesLabel: SKLabelNode!
    private var undoButton: SKNode!
    private var undoLabel: SKLabelNode!
    private var restartButton: SKNode!
    private var solvedOverlay: SKNode?

    // MARK: - Callbacks
    var onSolved: (() -> Void)?

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.07, blue: 0.18, alpha: 1)
        buildHUD()
        addStarfield()
        if gameState != nil { layoutBottles() }
    }

    // MARK: - Layout

    private func layoutBottles() {
        bottleNodes.values.forEach { $0.removeFromParent() }
        bottleNodes = [:]
        solvedOverlay?.removeFromParent()
        solvedOverlay = nil

        guard let gs = gameState else { return }
        let bottles = gs.bottles
        let count = bottles.count

        // Usable area: between HUD (top ~80pt) and buttons (bottom ~80pt).
        let usableTop    = size.height - 88
        let usableBottom = CGFloat(80)
        let usableWidth  = size.width - 16
        let usableHeight = usableTop - usableBottom

        let baseSpacing: CGFloat = 58
        let baseRowGap:  CGFloat = BottleNode.totalHeight + 28
        let minScale:    CGFloat = 0.42

        // Find the fewest rows where the resulting scale stays above minScale.
        func scaleFor(rows: Int) -> CGFloat {
            let perRow = Int(ceil(Double(count) / Double(rows)))
            let neededW = CGFloat(perRow) * baseSpacing
            let neededH = CGFloat(rows) * BottleNode.totalHeight + CGFloat(rows - 1) * baseRowGap
            return min(usableWidth / neededW, usableHeight / neededH, 1.0)
        }

        var numRows = 2
        while numRows < count && scaleFor(rows: numRows) < minScale {
            numRows += 1
        }

        let scale = max(scaleFor(rows: numRows), minScale)

        // Distribute bottles as evenly as possible across rows.
        var rowCounts = Array(repeating: count / numRows, count: numRows)
        for i in 0..<(count % numRows) { rowCounts[i] += 1 }

        let spacing = baseSpacing * scale
        let rowGap  = (BottleNode.totalHeight + 28) * scale

        // Centre the block vertically in the usable area.
        let blockH  = CGFloat(numRows) * BottleNode.totalHeight * scale + CGFloat(numRows - 1) * rowGap
        let blockTopY = usableBottom + (usableHeight + blockH) / 2 - BottleNode.totalHeight * scale

        var idx = 0
        for (row, rCount) in rowCounts.enumerated() {
            guard rCount > 0 else { continue }
            let rowY     = blockTopY - CGFloat(row) * (BottleNode.totalHeight * scale + rowGap)
            let rowWidth = CGFloat(rCount) * spacing
            let rowStartX = (size.width - rowWidth) / 2 + spacing / 2

            for col in 0..<rCount {
                let bottle = bottles[idx]
                let pos = CGPoint(x: rowStartX + CGFloat(col) * spacing, y: rowY)

                let node = BottleNode(bottleId: bottle.id, capacity: bottle.capacity)
                node.setScale(scale)
                node.position = pos
                node.restPosition = pos
                node.update(layers: bottle.layers)
                node.isSolved = bottle.isCompleted
                addChild(node)
                bottleNodes[bottle.id] = node
                idx += 1
            }
        }

        updateHUD()
    }

    private func syncBottleNodes() {
        guard let gs = gameState else { return }
        for bottle in gs.bottles {
            guard let node = bottleNodes[bottle.id] else { continue }
            node.update(layers: bottle.layers)
            node.isSelected = gs.selectedId == bottle.id
            node.isSolved = bottle.isCompleted
        }
        updateHUD()
    }

    // MARK: - HUD

    private func buildHUD() {
        let hudY = size.height - 52

        titleLabel = SKLabelNode(fontNamed: "Courier-Bold")
        titleLabel.fontSize = 16
        titleLabel.fontColor = SKColor(white: 0.9, alpha: 1)
        titleLabel.position = CGPoint(x: size.width / 2, y: hudY)
        titleLabel.zPosition = 50
        addChild(titleLabel)

        movesLabel = SKLabelNode(fontNamed: "Courier")
        movesLabel.fontSize = 12
        movesLabel.fontColor = SKColor(white: 0.6, alpha: 1)
        movesLabel.position = CGPoint(x: size.width / 2, y: hudY - 22)
        movesLabel.zPosition = 50
        addChild(movesLabel)

        // Undo button — bottom left
        undoButton = makeButton(label: "↩ Undo (5)", width: 110, name: "undoBtn")
        undoButton.position = CGPoint(x: 68, y: 44)
        undoButton.zPosition = 50
        addChild(undoButton)

        // Restart button — bottom right
        restartButton = makeButton(label: "↺ Restart", width: 100, name: "restartBtn")
        restartButton.position = CGPoint(x: size.width - 62, y: 44)
        restartButton.zPosition = 50
        addChild(restartButton)
    }

    private func makeButton(label text: String, width: CGFloat, name: String) -> SKNode {
        let node = SKNode()
        node.name = name

        let h: CGFloat = 34
        let bg = SKShapeNode(rect: CGRect(x: -width / 2, y: -h / 2, width: width, height: h), cornerRadius: 8)
        bg.fillColor = SKColor(red: 0.18, green: 0.15, blue: 0.35, alpha: 1)
        bg.strokeColor = SKColor(red: 0.61, green: 0.32, blue: 0.88, alpha: 0.7)
        bg.lineWidth = 1.5
        bg.name = name
        node.addChild(bg)

        let lbl = SKLabelNode(fontNamed: "Courier-Bold")
        lbl.text = text
        lbl.fontSize = 12
        lbl.fontColor = SKColor(white: 0.9, alpha: 1)
        lbl.verticalAlignmentMode = .center
        lbl.name = name
        node.addChild(lbl)

        // Store label ref on undo button so we can update the count
        if name == "undoBtn" { undoLabel = lbl }

        return node
    }

    private func updateHUD() {
        guard let gs = gameState else { return }
        titleLabel?.text = gs.currentLevel.name
        movesLabel?.text = "Moves: \(gs.moves)"

        let undosLeft = gs.undosRemaining
        undoLabel?.text = "↩ Undo (\(undosLeft))"
        undoButton?.alpha = gs.canUndo ? 1.0 : 0.35
        undoLabel?.fontColor = gs.canUndo ? SKColor(white: 0.9, alpha: 1) : SKColor(white: 0.5, alpha: 1)
    }

    // MARK: - Touch

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        handleTap(at: touch.location(in: self))
    }

    private func handleTap(at point: CGPoint) {
        guard let gs = gameState else { return }
        if gs.isSolved { return }

        // Check HUD buttons first
        let tappedNames = nodes(at: point).compactMap { $0.name }

        if tappedNames.contains("undoBtn") {
            guard gs.canUndo else { return }
            gs.undo()
            syncBottleNodes()
            return
        }

        if tappedNames.contains("restartBtn") {
            gs.reset()
            layoutBottles()
            return
        }

        // Bottle taps
        for (id, node) in bottleNodes {
            if node.contains(point) {
                let poured = gs.tap(bottleId: id)
                syncBottleNodes()
                if poured { animatePour(toId: id) }
                if gs.isSolved { showSolvedOverlay() }
                return
            }
        }

        // Background tap — deselect
        if gs.selectedId != nil {
            gs.tap(bottleId: -1)
            syncBottleNodes()
        }
    }

    // MARK: - Animations

    private func animatePour(toId: Int) {
        guard let node = bottleNodes[toId] else { return }
        let bounce = SKAction.sequence([
            .scale(to: 1.06, duration: 0.07),
            .scale(to: 1.0,  duration: 0.07),
        ])
        node.run(bounce)
    }

    private func showSolvedOverlay() {
        let overlay = SKNode()
        overlay.zPosition = 100

        let bg = SKShapeNode(
            rect: CGRect(x: size.width / 2 - 120, y: size.height / 2 - 50, width: 240, height: 100),
            cornerRadius: 12
        )
        bg.fillColor = SKColor(red: 0.1, green: 0.08, blue: 0.22, alpha: 0.95)
        bg.strokeColor = .systemYellow
        bg.lineWidth = 2
        overlay.addChild(bg)

        let label = SKLabelNode(fontNamed: "Courier-Bold")
        label.text = "✨ Solved! ✨"
        label.fontSize = 22
        label.fontColor = .systemYellow
        label.position = CGPoint(x: size.width / 2, y: size.height / 2 + 16)
        overlay.addChild(label)

        let sub = SKLabelNode(fontNamed: "Courier")
        sub.text = "Moves: \(gameState.moves)  •  next level soon…"
        sub.fontSize = 12
        sub.fontColor = SKColor(white: 0.8, alpha: 1)
        sub.position = CGPoint(x: size.width / 2, y: size.height / 2 - 8)
        overlay.addChild(sub)

        addChild(overlay)
        solvedOverlay = overlay

        overlay.setScale(0.5)
        overlay.alpha = 0
        overlay.run(.group([
            .fadeIn(withDuration: 0.25),
            .scale(to: 1.0, duration: 0.25),
        ]))

        onSolved?()
    }

    // MARK: - Background

    private func addStarfield() {
        for _ in 0..<40 {
            let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 0.5...1.5))
            star.fillColor = SKColor(white: 1, alpha: CGFloat.random(in: 0.3...0.8))
            star.strokeColor = .clear
            star.position = CGPoint(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height)
            )
            star.zPosition = -1
            addChild(star)
            let twinkle = SKAction.sequence([
                .fadeAlpha(to: 0.15, duration: Double.random(in: 0.8...2.0)),
                .fadeAlpha(to: CGFloat.random(in: 0.5...0.9), duration: Double.random(in: 0.8...2.0)),
            ])
            star.run(.repeatForever(twinkle))
        }
    }
}
