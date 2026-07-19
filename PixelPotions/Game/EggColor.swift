import SpriteKit

enum EggColor: String, CaseIterable, Codable {
    case red, blue, green, yellow, purple, orange, pink, white

    var imageName: String { rawValue.capitalized + "Egg" }

    var skColor: SKColor {
        switch self {
        case .red:    return SKColor(red: 0.88, green: 0.32, blue: 0.32, alpha: 1)
        case .blue:   return SKColor(red: 0.32, green: 0.53, blue: 0.88, alpha: 1)
        case .green:  return SKColor(red: 0.32, green: 0.75, blue: 0.47, alpha: 1)
        case .yellow: return SKColor(red: 0.91, green: 0.83, blue: 0.30, alpha: 1)
        case .purple: return SKColor(red: 0.61, green: 0.32, blue: 0.88, alpha: 1)
        case .orange: return SKColor(red: 0.88, green: 0.55, blue: 0.32, alpha: 1)
        case .pink:   return SKColor(red: 0.88, green: 0.32, blue: 0.72, alpha: 1)
        case .white:  return SKColor(red: 0.95, green: 0.95, blue: 0.92, alpha: 1)
        }
    }

    var shimmerColor: SKColor {
        switch self {
        case .red:    return SKColor(red: 0.94, green: 0.47, blue: 0.47, alpha: 1)
        case .blue:   return SKColor(red: 0.47, green: 0.66, blue: 0.94, alpha: 1)
        case .green:  return SKColor(red: 0.47, green: 0.85, blue: 0.60, alpha: 1)
        case .yellow: return SKColor(red: 0.97, green: 0.91, blue: 0.47, alpha: 1)
        case .purple: return SKColor(red: 0.72, green: 0.47, blue: 0.94, alpha: 1)
        case .orange: return SKColor(red: 0.94, green: 0.68, blue: 0.47, alpha: 1)
        case .pink:   return SKColor(red: 0.94, green: 0.47, blue: 0.82, alpha: 1)
        case .white:  return SKColor(red: 1.00, green: 1.00, blue: 1.00, alpha: 1)
        }
    }
}
