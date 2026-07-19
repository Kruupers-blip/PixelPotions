class GameState {
    private(set) var bottles: [Bottle] = []
    private(set) var moves: Int = 0
    private(set) var selectedId: Int? = nil
    private(set) var isSolved: Bool = false
    private(set) var currentLevel: Level
    private(set) var undosRemaining: Int = 5

    private var history: [[Bottle]] = []

    init(level: Level) {
        self.currentLevel = level
        reset()
    }

    func reset() {
        bottles = currentLevel.makeBottles()
        moves = 0
        selectedId = nil
        isSolved = false
        history = []
        undosRemaining = 5
    }

    func loadLevel(_ level: Level) {
        currentLevel = level
        reset()
    }

    @discardableResult
    func tap(bottleId: Int) -> Bool {
        guard let bottle = bottles.first(where: { $0.id == bottleId }) else { return false }

        if selectedId == nil {
            if !bottle.isEmpty { selectedId = bottleId }
            return false
        }

        if selectedId == bottleId {
            selectedId = nil
            return false
        }

        guard let fromId = selectedId else { return false }
        let from = bottles.first(where: { $0.id == fromId })!

        if case .success = GameLogic.canPour(from: from, to: bottle) {
            history.append(bottles)
            bottles = GameLogic.pour(from: fromId, to: bottleId, in: bottles)!
            moves += 1
            selectedId = nil
            isSolved = GameLogic.isSolved(bottles)
            return true
        } else {
            selectedId = bottle.isEmpty ? nil : bottleId
            return false
        }
    }

    func undo() {
        guard undosRemaining > 0, let prev = history.popLast() else { return }
        bottles = prev
        moves = max(0, moves - 1)
        selectedId = nil
        isSolved = false
        undosRemaining -= 1
    }

    var canUndo: Bool { !history.isEmpty && undosRemaining > 0 }
}
