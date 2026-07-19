import Foundation

enum LevelGenerator {

    /// Generate a level by shuffling a pool of colors so each color appears
    /// exactly `capacity` times, distributed randomly across the filled bottles.
    /// This guarantees correct color counts and produces genuinely mixed puzzles.
    static func generate(
        id: Int,
        name: String,
        colors: [EggColor],
        emptyBottles: Int = 2,
        capacity: Int = 4,
        seed: UInt64? = nil
    ) -> Level {
        // Build a pool with exactly `capacity` of each color and shuffle it.
        var pool: [EggColor] = colors.flatMap { Array(repeating: $0, count: capacity) }

        if let seed {
            pool = seededShuffle(pool, seed: seed)
        } else {
            pool.shuffle()
        }

        // Slice pool into filled bottles.
        let bottles: [[EggColor]] = (0..<colors.count).map { i in
            Array(pool[(i * capacity)..<((i + 1) * capacity)])
        }

        return Level(
            id: id,
            name: name,
            bottles: bottles,
            emptyBottles: emptyBottles,
            capacity: capacity
        )
    }

    // Fisher-Yates with a simple LCG so levels are reproducible if needed.
    private static func seededShuffle<T>(_ array: [T], seed: UInt64) -> [T] {
        var arr = array
        var rng = seed
        for i in stride(from: arr.count - 1, through: 1, by: -1) {
            rng = rng &* 6364136223846793005 &+ 1442695040888963407
            let j = Int(rng >> 33) % (i + 1)
            arr.swapAt(i, j)
        }
        return arr
    }
}
