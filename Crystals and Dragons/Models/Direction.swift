import Foundation

/// Направления движения героя в лабиринте.
/// Соответствуют сторонам света и используются для навигации между комнатами.
enum Direction: String, CaseIterable {
    case north = "N"
    case south = "S"
    case east = "E"
    case west = "W"
    
    /// Возвращает противоположное направление.
    var opposite: Direction {
        switch self {
        case .north: return .south
        case .south: return .north
        case .east: return .west
        case .west: return .east
        }
    }
}
