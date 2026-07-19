enum PourError: Error {
    case sameBottle, sourceEmpty, destinationFull, colorMismatch
}

struct GameLogic {

    static func canPour(from: Bottle, to: Bottle) -> Result<Void, PourError> {
        if from.id == to.id        { return .failure(.sameBottle) }
        if from.isEmpty            { return .failure(.sourceEmpty) }
        if to.isFull               { return .failure(.destinationFull) }
        if let top = to.topColor, top != from.topColor! {
            return .failure(.colorMismatch)
        }
        return .success(())
    }

    /// Returns updated bottles after pouring, or nil if the move is illegal.
    static func pour(from fromId: Int, to toId: Int, in bottles: [Bottle]) -> [Bottle]? {
        var bottles = bottles
        guard
            let fi = bottles.firstIndex(where: { $0.id == fromId }),
            let ti = bottles.firstIndex(where: { $0.id == toId })
        else { return nil }

        guard case .success = canPour(from: bottles[fi], to: bottles[ti]) else { return nil }

        let color = bottles[fi].topColor!
        let moving = bottles[fi].topRunCount
        let space  = bottles[ti].capacity - bottles[ti].layers.count
        let amount = min(moving, space)

        bottles[fi].layers.removeLast(amount)
        bottles[ti].layers.append(contentsOf: Array(repeating: color, count: amount))

        return bottles
    }

    static func isSolved(_ bottles: [Bottle]) -> Bool {
        bottles.allSatisfy { $0.isSolved }
    }
}
