import Foundation

/// Генератор связного лабиринта.
/// Создаёт прямоугольную сетку комнат и соединяет их проходами.
final class LabyrinthGenerator {
    
    /// Вероятность добавления дополнительной двери между соседними комнатами.
    private static let extraDoorProbability = 0.3
    
    // MARK: - Публичные методы
    
    /// Генерирует лабиринт с указанным количеством комнат.
    /// - Parameter roomsCount: Требуемое количество комнат.
    /// - Returns: Кортеж, содержащий:
    ///   - grid: Двумерный массив комнат.
    ///   - allRooms: Плоский список всех созданных комнат.
    static func generate(roomsCount: Int) -> (grid: [[Room?]], allRooms: [Room]) {
        
        // Определяем размеры сетки
        let (rows, cols) = calculateGridSize(for: roomsCount)
        
        // Создаём пустую сетку и заполняем комнатами
        let (grid, allRooms) = createRooms(rows: rows, cols: cols, count: roomsCount)
        
        // Строим связный лабиринт через рекурсивный обход
        if let startRoom = allRooms.first {
            carveMaze(from: startRoom, in: grid, rows: rows, cols: cols)
        }
        
        // Добавляем случайные дополнительные двери
        addExtraDoors(to: allRooms, in: grid, rows: rows, cols: cols)
        
        return (grid, allRooms)
    }
    
    // MARK: - Приватные методы
    
    /// Вычисляет размеры сетки, необходимые для размещения указанного количества комнат.
    private static func calculateGridSize(for roomsCount: Int) -> (rows: Int, cols: Int) {
        let cols = Int(ceil(sqrt(Double(roomsCount))))
        let rows = Int(ceil(Double(roomsCount) / Double(cols)))
        return (rows, cols)
    }
    
    /// Создаёт комнаты и заполняет ими сетку.
    private static func createRooms(rows: Int, cols: Int, count: Int) -> (grid: [[Room?]], allRooms: [Room]) {
        var grid = [[Room?]](repeating: [Room?](repeating: nil, count: cols), count: rows)
        var allRooms: [Room] = []
        
        for y in 0..<rows {
            for x in 0..<cols {
                let index = y * cols + x
                if index < count {
                    let room = Room(x: x, y: y)
                    grid[y][x] = room
                    allRooms.append(room)
                }
            }
        }
        
        return (grid, allRooms)
    }
    
    /// Рекурсивно строит связный лабиринт, начиная с указанной комнаты.
    private static func carveMaze(from room: Room, in grid: [[Room?]], rows: Int, cols: Int) {
        let directions = Direction.allCases.shuffled()
        
        for direction in directions {
            let (nx, ny) = nextCoordinates(from: room, direction: direction)
            
            // Проверяем, что соседняя комната существует и ещё не имеет дверей
            guard ny >= 0 && ny < rows && nx >= 0 && nx < cols,
                  let neighbor = grid[ny][nx],
                  neighbor.doors.isEmpty else {
                continue
            }
            
            // Соединяем комнаты
            room.doors[direction] = neighbor
            neighbor.doors[direction.opposite] = room
            
            // Продолжаем обход из соседней комнаты
            carveMaze(from: neighbor, in: grid, rows: rows, cols: cols)
        }
    }
    
    /// Добавляет случайные дополнительные двери между соседними комнатами.
    private static func addExtraDoors(to rooms: [Room], in grid: [[Room?]], rows: Int, cols: Int) {
        for room in rooms {
            for direction in Direction.allCases where Double.random(in: 0...1) < extraDoorProbability {
                let (nx, ny) = nextCoordinates(from: room, direction: direction)
                
                guard ny >= 0 && ny < rows && nx >= 0 && nx < cols,
                      let neighbor = grid[ny][nx],
                      room.doors[direction] == nil else {
                    continue
                }
                
                // Добавляем двустороннюю связь
                room.doors[direction] = neighbor
                neighbor.doors[direction.opposite] = room
            }
        }
    }
    
    /// Вычисляет координаты соседней комнаты в указанном направлении.
    private static func nextCoordinates(from room: Room, direction: Direction) -> (Int, Int) {
        switch direction {
        case .north: return (room.x, room.y - 1)
        case .south: return (room.x, room.y + 1)
        case .west:  return (room.x - 1, room.y)
        case .east:  return (room.x + 1, room.y)
        }
    }
}
