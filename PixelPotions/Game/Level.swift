struct Level {
    let id: Int
    let name: String
    let bottles: [[EggColor]]  // initial layers per bottle (bottom to top)
    let emptyBottles: Int
    let capacity: Int

    func makeBottles() -> [Bottle] {
        var result: [Bottle] = bottles.enumerated().map { i, layers in
            Bottle(id: i, layers: layers, capacity: capacity)
        }
        let offset = bottles.count
        for i in 0..<emptyBottles {
            result.append(Bottle(id: offset + i, layers: [], capacity: capacity))
        }
        return result
    }
}

enum Levels {
    static let all: [Level] = [
        Level(
            id: 1, name: "Beginner's Brew",
            bottles: [
                [.red, .blue, .red, .blue],
                [.blue, .red, .blue, .red],
            ],
            emptyBottles: 2, capacity: 4
        ),
        Level(
            id: 2, name: "Mushroom Mix",
            bottles: [
                [.red, .green, .blue, .red],
                [.blue, .red, .green, .blue],
                [.green, .blue, .red, .green],
            ],
            emptyBottles: 2, capacity: 4
        ),
        Level(
            id: 3, name: "Forest Potions",
            bottles: [
                [.purple, .orange, .white, .purple],
                [.white, .purple, .yellow, .white],
                [.orange, .white, .purple, .orange],
                [.yellow, .orange, .yellow, .yellow],
            ],
            emptyBottles: 2, capacity: 4
        ),
        Level(
            id: 4, name: "Witch's Pantry",
            bottles: [
                [.red, .purple, .blue, .green],
                [.blue, .green, .purple, .red],
                [.purple, .red, .green, .blue],
                [.green, .blue, .red, .purple],
            ],
            emptyBottles: 2, capacity: 4
        ),
        Level(
            id: 5, name: "Cauldron Chaos",
            bottles: [
                [.red, .orange, .yellow, .green],
                [.green, .yellow, .orange, .red],
                [.orange, .green, .red, .yellow],
                [.yellow, .red, .green, .orange],
                [.purple, .white, .purple, .white],
                [.white, .purple, .white, .purple],
            ],
            emptyBottles: 2, capacity: 4
        ),
        
        Level(
            id: 6, name: "Crystal Cavern",
            bottles: [
                [.red, .blue, .green, .yellow],
                [.yellow, .green, .blue, .red],
                [.blue, .yellow, .red, .green],
                [.green, .red, .yellow, .blue],
            ],
            emptyBottles: 2, capacity: 4
        ),

        Level(
            id: 7, name: "Dragon's Elixir",
            bottles: [
                [.orange, .purple, .white, .red],
                [.red, .white, .purple, .orange],
                [.yellow, .orange, .red, .purple],
                [.purple, .yellow, .orange, .white],
                [.white, .red, .yellow, .yellow],
            ],
            emptyBottles: 2, capacity: 4
        ),

        Level(
            id: 8, name: "Moonlight Mixture",
            bottles: [
                [.blue, .red, .yellow, .white],
                [.white, .yellow, .purple, .blue],
                [.red, .blue, .white, .yellow],
                [.yellow, .white, .blue, .purple],
                [.red, .purple, .red, .purple],
            ],
            emptyBottles: 2, capacity: 4
        ),

        Level(
            id: 9, name: "Wizard's Workshop",
            bottles: [
                [.red, .yellow, .white, .green],
                [.purple, .orange, .orange, .white],
                [.blue, .orange, .purple, .orange],
                [.red, .white, .green, .blue],
                [.purple, .blue, .yellow, .purple],
                [.red, .yellow, .blue, .yellow],
                [.green, .green, .red, .white],
            ],
            emptyBottles: 2, capacity: 4
        ),

        Level(
            id: 10, name: "Ancient Alchemy",
            bottles: [
                [.orange, .white, .purple, .yellow],
                [.purple, .yellow, .orange, .blue],
                [.red, .green, .green, .orange],
                [.red, .green, .yellow, .blue],
                [.red, .purple, .orange, .yellow],
                [.white, .blue, .white, .white],
                [.red, .green, .purple, .blue],
            ],
            emptyBottles: 2, capacity: 4
        ),

        Level(
            id: 11, name: "Forbidden Flask",
            bottles: [
                [.white, .yellow, .purple, .yellow],
                [.purple, .orange, .red, .white],
                [.orange, .green, .red, .yellow],
                [.blue, .green, .purple, .green],
                [.orange, .blue, .purple, .yellow],
                [.white, .blue, .red, .white],
                [.orange, .green, .red, .blue],
            ],
            emptyBottles: 2, capacity: 4
        ),

        Level(
            id: 12, name: "Potion Labyrinth",
            bottles: [
                [.orange, .blue, .red, .green],
                [.red, .green, .white, .yellow],
                [.purple, .purple, .blue, .blue],
                [.white, .purple, .yellow, .yellow],
                [.orange, .green, .blue, .red],
                [.green, .red, .yellow, .white],
                [.purple, .orange, .white, .orange],
            ],
            emptyBottles: 2, capacity: 4
        ),

        Level(
            id: 13, name: "Sorcerer's Trial",
            bottles: [
                [.yellow, .yellow, .blue, .purple],
                [.orange, .blue, .yellow, .orange],
                [.white, .purple, .blue, .orange],
                [.green, .white, .yellow, .purple],
                [.red, .green, .green, .red],
                [.green, .purple, .red, .red],
                [.blue, .orange, .white, .white],
            ],
            emptyBottles: 2, capacity: 4
        ),

        Level(
            id: 14, name: "Chaos Cauldron II",
            bottles: [
                [.orange, .red, .white, .yellow],
                [.purple, .yellow, .blue, .blue],
                [.yellow, .red, .purple, .purple],
                [.orange, .yellow, .orange, .red],
                [.white, .green, .blue, .orange],
                [.white, .white, .green, .blue],
                [.red, .green, .green, .purple],
            ],
            emptyBottles: 3, capacity: 4
        ),

        Level(
            id: 15, name: "Grandmaster's Brew",
            bottles: [
                [.green, .white, .white, .yellow],
                [.orange, .purple, .red, .red],
                [.purple, .green, .white, .orange],
                [.green, .white, .orange, .yellow],
                [.red, .red, .blue, .blue],
                [.orange, .yellow, .purple, .blue],
                [.yellow, .green, .blue, .purple],
            ],
            emptyBottles: 3, capacity: 4
        ),
    ]

    static func level(id: Int) -> Level? {
        all.first { $0.id == id }
    }
}
