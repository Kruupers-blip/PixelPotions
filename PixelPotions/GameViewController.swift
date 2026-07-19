import UIKit
import SpriteKit

class GameViewController: UIViewController {

    private var skView: SKView!
    private var currentLevelIndex = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        skView.ignoresSiblingOrder = true
        view.addSubview(skView)
        showStartScreen()
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var prefersStatusBarHidden: Bool { true }

    private func showStartScreen() {
        currentLevelIndex = 0
        let scene = StartScene(size: skView.bounds.size)
        scene.scaleMode = .resizeFill
        scene.onStart = { [weak self] in
            self?.startCurrentLevel()
        }
        skView.presentScene(scene, transition: .fade(withDuration: 0.4))
    }

    private func level(at index: Int) -> Level {
        if index < Levels.all.count {
            return Levels.all[index]
        }
        return LevelGenerator.generate(
            id: index + 1,
            name: generatedLevelName(index: index),
            colors: colorsForIndex(index),
            emptyBottles: emptyBottlesForIndex(index),
            capacity: 4
        )
    }

    /// Number of colors scales from 4 up to 8 as levels increase.
    private func colorsForIndex(_ index: Int) -> [EggColor] {
        let all: [EggColor] = [.red, .blue, .green, .yellow, .purple, .orange, .pink, .white]
        let count = min(4 + (index - Levels.all.count) / 3, all.count)
        return Array(all.prefix(count))
    }

    /// More colors = one extra empty bottle to keep it fair.
    private func emptyBottlesForIndex(_ index: Int) -> Int {
        let colors = colorsForIndex(index).count
        return colors >= 7 ? 3 : 2
    }

    private func generatedLevelName(index: Int) -> String {
        let number = index + 1
        let names = [
            "Mystic Vials", "Enchanted Flask", "Alchemist's Dream",
            "Potion Storm", "Arcane Depths", "Shadow Brew",
            "Starlight Mix", "Crimson Elixir", "Emerald Draught",
            "Void Tincture", "Celestial Blend", "Phantom Potion",
        ]
        let nameIndex = (index - Levels.all.count) % names.count
        return "Lv \(number): \(names[nameIndex])"
    }

    private func startCurrentLevel() {
        let level = level(at: currentLevelIndex)
        let state = GameState(level: level)
        let scene = GameScene(size: skView.bounds.size)
        scene.scaleMode = .resizeFill
        scene.gameState = state
        scene.onSolved = { [weak self] in
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self?.advanceLevel()
            }
        }
        skView.presentScene(scene, transition: .fade(withDuration: 0.3))
    }

    private func advanceLevel() {
        currentLevelIndex += 1
        startCurrentLevel()
    }
}
