import Foundation

/// Поиск кратчайшего пути в лабиринте.
/// Использует алгоритм BFS (поиск в ширину) для нахождения минимального расстояния между комнатами.
struct PathFinder {
    
    /// Находит кратчайшее расстояние между двумя комнатами.
    /// - Parameters:
    ///   - start: Начальная комната.
    ///   - target: Целевая комната.
    /// - Returns: Минимальное количество шагов между комнатами или nil, если путь не существует.
    static func shortestDistance(from start: Room, to target: Room) -> Int? {
        
        // BFS: хранит комнату и текущее расстояние до неё
        var queue = [(room: Room, distance: Int)]()
        queue.append((start, 0))
        
        // Множество посещённых комнат (предотвращает зацикливание)
        var visited = Set<Room>()
        visited.insert(start)
        
        while !queue.isEmpty {
            let (currentRoom, currentDistance) = queue.removeFirst()
            
            // Если достигли целевой комнаты — возвращаем расстояние
            if currentRoom === target {
                return currentDistance
            }
            
            // Проверяем все возможные направления из текущей комнаты
            for direction in Direction.allCases {
                if let nextRoom = currentRoom.doors[direction],
                   !visited.contains(nextRoom) {
                    visited.insert(nextRoom)
                    queue.append((nextRoom, currentDistance + 1))
                }
            }
        }
        
        // Если очередь опустела, а target не найден — пути нет
        return nil
    }
}
