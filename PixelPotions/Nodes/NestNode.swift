import UIKit
import SpriteKit

/// Pixel-art style potion bottle drawn entirely in SpriteKit.
/// All sizes are in points; set `pixelScale` to snap to a pixel grid.
class BottleNode: SKNode {

    // MARK: - Layout constants
    static let bodyWidth:  CGFloat = 40
    static let bodyHeight: CGFloat = 96
    static let neckWidth:  CGFloat = 16
    static let neckHeight: CGFloat = 18
    static let capHeight:  CGFloat = 8
    static let layerHeight: CGFloat = bodyHeight / 4   // 4-layer capacity

    let bottleId: Int
    private let capacity: Int
    var restPosition: CGPoint = .zero  // set by GameScene after placement

    private var layerNodes: [SKNode] = []
    private var shimmerNode: SKShapeNode?
    private var bodyNode: SKShapeNode!
    private var neckNode: SKShapeNode!
    private var capNode: SKShapeNode!
    private var glowNode: SKEffectNode?
    private var solvedStars: [SKLabelNode] = []

    var isSelected: Bool = false {
        didSet { updateSelection() }
    }

    var isSolved: Bool = false {
        didSet { updateSolvedState() }
    }

    init(bottleId: Int, capacity: Int) {
        self.bottleId = bottleId
        self.capacity = capacity
        super.init()
        buildBase()
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Build

    private func buildBase() {
        // Body
        let bodyRect = CGRect(
            x: -BottleNode.bodyWidth / 2,
            y: 0,
            width: BottleNode.bodyWidth,
            height: BottleNode.bodyHeight
        )
        bodyNode = pixelRoundedRect(bodyRect, cornerRadius: 6)
        bodyNode.fillColor = SKColor(white: 1, alpha: 0.08)
        bodyNode.strokeColor = SKColor(white: 0.7, alpha: 0.9)
        bodyNode.lineWidth = 2
        bodyNode.zPosition = 10
        addChild(bodyNode)

        // Neck
        let neckRect = CGRect(
            x: -BottleNode.neckWidth / 2,
            y: BottleNode.bodyHeight,
            width: BottleNode.neckWidth,
            height: BottleNode.neckHeight
        )
        neckNode = pixelRoundedRect(neckRect, cornerRadius: 2)
        neckNode.fillColor = SKColor(white: 1, alpha: 0.08)
        neckNode.strokeColor = SKColor(white: 0.7, alpha: 0.9)
        neckNode.lineWidth = 2
        neckNode.zPosition = 10
        addChild(neckNode)

        // Cap
        let capRect = CGRect(
            x: -BottleNode.neckWidth / 2 - 2,
            y: BottleNode.bodyHeight + BottleNode.neckHeight,
            width: BottleNode.neckWidth + 4,
            height: BottleNode.capHeight
        )
        capNode = pixelRoundedRect(capRect, cornerRadius: 2)
        capNode.fillColor = SKColor(white: 0.4, alpha: 1)
        capNode.strokeColor = .clear
        capNode.zPosition = 11
        addChild(capNode)

        // Glass shine strip
        let shineRect = CGRect(x: -BottleNode.bodyWidth / 2 + 6, y: 6, width: 4, height: BottleNode.bodyHeight - 14)
        let shine = pixelRoundedRect(shineRect, cornerRadius: 2)
        shine.fillColor = SKColor(white: 1, alpha: 0.18)
        shine.strokeColor = .clear
        shine.zPosition = 15
        addChild(shine)
    }

    // MARK: - Update layers

    func update(layers: [EggColor]) {
        layerNodes.forEach { $0.removeFromParent() }
        layerNodes = []
        shimmerNode?.removeFromParent()
        shimmerNode = nil

        let lh = BottleNode.layerHeight
        // Eggs are slightly smaller than the slot so they look stacked, not squashed.
        let eggW = BottleNode.bodyWidth - 6
        let eggH = lh - 2

        for (i, color) in layers.enumerated() {
            // Centre each egg in its slot; overlap slightly so they look snugly stacked.
            let y = CGFloat(i) * lh + lh / 2

            let node = eggNode(for: color, width: eggW, height: eggH)
            node.position = CGPoint(x: 0, y: y)
            node.zPosition = 5
            addChild(node)
            layerNodes.append(node)
        }

        capNode.fillColor = layers.last?.skColor ?? SKColor(white: 0.4, alpha: 1)
    }

    /// Returns an SKSpriteNode using the named asset, or an oval fallback if the asset isn't in the catalog.
    private func eggNode(for color: EggColor, width: CGFloat, height: CGFloat) -> SKNode {
        if UIImage(named: color.imageName) != nil {
            let sprite = SKSpriteNode(imageNamed: color.imageName)
            sprite.size = CGSize(width: width, height: height)
            return sprite
        }

        // Fallback: coloured egg oval.
        let path = eggPath(width: width, height: height)
        let shape = SKShapeNode(path: path)
        shape.fillColor = color.skColor
        shape.strokeColor = color.shimmerColor
        shape.lineWidth = 1
        return shape
    }

    /// Egg-shaped bezier path centred on (0, 0).
    private func eggPath(width: CGFloat, height: CGFloat) -> CGPath {
        // A slightly top-heavy oval to suggest an egg.
        let path = CGMutablePath()
        let w = width / 2, h = height / 2
        // Use an ellipse as a simple stand-in; swap for a real egg curve once you have assets.
        path.addEllipse(in: CGRect(x: -w, y: -h, width: width, height: height))
        return path
    }

    // MARK: - Selection / solved visuals

    private func updateSelection() {
        let liftAmount = 14 * xScale   // scale the lift with the node's current scale
        let targetPos = isSelected
            ? CGPoint(x: restPosition.x, y: restPosition.y + liftAmount)
            : restPosition
        let targetStroke: SKColor = isSelected ? .white : SKColor(white: 0.7, alpha: 0.9)
        let targetWidth: CGFloat = isSelected ? 2.5 : 2

        let move = SKAction.move(to: targetPos, duration: 0.12)
        move.timingMode = .easeOut
        run(move)

        bodyNode.strokeColor = targetStroke
        bodyNode.lineWidth = targetWidth
        neckNode.strokeColor = targetStroke
        neckNode.lineWidth = targetWidth
    }

    private func updateSolvedState() {
        solvedStars.forEach { $0.removeFromParent() }
        solvedStars = []

        guard isSolved else {
            bodyNode.strokeColor = SKColor(white: 0.7, alpha: 0.9)
            return
        }

        bodyNode.strokeColor = .systemYellow

        let positions: [(CGFloat, CGFloat)] = [
            (-BottleNode.bodyWidth / 2 - 6, BottleNode.bodyHeight + BottleNode.neckHeight),
            ( BottleNode.bodyWidth / 2 - 2, BottleNode.bodyHeight + BottleNode.neckHeight),
        ]
        for (x, y) in positions {
            let star = SKLabelNode(text: "✦")
            star.fontSize = 10
            star.fontColor = .systemYellow
            star.position = CGPoint(x: x, y: y)
            star.zPosition = 20
            addChild(star)
            solvedStars.append(star)

            let pulse = SKAction.sequence([
                .scale(to: 1.3, duration: 0.4),
                .scale(to: 1.0, duration: 0.4),
            ])
            star.run(.repeatForever(pulse))
        }
    }

    // MARK: - Helpers

    private func pixelRoundedRect(_ rect: CGRect, cornerRadius: CGFloat) -> SKShapeNode {
        SKShapeNode(rect: rect, cornerRadius: cornerRadius)
    }

    /// Total height including neck and cap
    static var totalHeight: CGFloat {
        bodyHeight + neckHeight + capHeight
    }
}
