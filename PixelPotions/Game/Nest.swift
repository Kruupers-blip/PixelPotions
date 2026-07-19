struct Bottle: Equatable {
    let id: Int
    var layers: [EggColor]  // index 0 = bottom
    let capacity: Int

    var isEmpty: Bool { layers.isEmpty }
    var isFull: Bool { layers.count == capacity }

    var topColor: EggColor? { layers.last }

    /// Number of consecutive same-color layers at the top.
    var topRunCount: Int {
        guard let top = topColor else { return 0 }
        var count = 0
        for color in layers.reversed() {
            if color == top { count += 1 } else { break }
        }
        return count
    }

    /// True when the bottle is fully filled with a single color (used for win detection).
    /// Empty bottles are considered "done" for win-checking purposes.
    var isSolved: Bool {
        guard layers.count == capacity else { return isEmpty }
        return layers.allSatisfy { $0 == layers[0] }
    }

    /// True only when full and single-color — used for the visual glow, not win detection.
    var isCompleted: Bool {
        guard layers.count == capacity else { return false }
        return layers.allSatisfy { $0 == layers[0] }
    }
}
