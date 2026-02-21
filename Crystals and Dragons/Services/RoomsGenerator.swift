import Foundation

/// Генератор игрового мира.
/// Координирует создание лабиринта, размещение предметов и проверку валидности мира.
final class RoomsGenerator {
    
    /// Максимальное количество попыток генерации мира.
    private static let maxAttempts = 3
    
    /// Базовый запас шагов сверх минимально необходимых.
    private static let stepBuffer = 5
    
    // MARK: - Публичные методы
    
    /// Генерирует игровой мир с указанным количеством комнат.
    /// - Parameters:
    ///   - roomsCount: Требуемое количество комнат.
    ///   - maxSteps: Опциональный лимит шагов.
    ///   - attempt: Номер текущей попытки генерации.
    /// - Returns: Кортеж, содержащий сетку комнат, стартовую комнату, комнаты с ключом и сундуком, и лимит шагов.
    static func generate(
        roomsCount: Int,
        maxSteps: Int? = nil,
        attempt: Int = 1
    ) -> (grid: [[Room?]], startRoom: Room, keyRoom: Room, chestRoom: Room, maxSteps: Int) {
        
        // Генерируем лабиринт
        let (grid, allRooms) = LabyrinthGenerator.generate(roomsCount: roomsCount)
        let startRoom = allRooms[0]
        
        // Размещаем предметы
        let placer = ItemPlacer()
        let (keyRoom, chestRoom) = placer.placeItems(in: allRooms, startRoom: startRoom)
        
        // Проверяем достижимость ключа и сундука от стартовой комнаты
        guard let distToKey = PathFinder.shortestDistance(from: startRoom, to: keyRoom),
              let distToChest = PathFinder.shortestDistance(from: startRoom, to: chestRoom) else {
            return handleGenerationFailure(roomsCount: roomsCount, maxSteps: maxSteps, attempt: attempt)
        }
        
        // Вычисляем финальный лимит шагов
        let finalMaxSteps = calculateMaxSteps(
            provided: maxSteps,
            distToKey: distToKey,
            distToChest: distToChest
        )
        
        // Проверяем, что лимит шагов достаточен для достижения целей
        guard isStepsLimitSufficient(
            distToKey: distToKey,
            distToChest: distToChest,
            maxSteps: finalMaxSteps
        ) else {
            return handleGenerationFailure(roomsCount: roomsCount, maxSteps: maxSteps, attempt: attempt)
        }
        
        return (grid, startRoom, keyRoom, chestRoom, finalMaxSteps)
    }
    
    // MARK: - Приватные методы
    
    /// Вычисляет лимит шагов.
    private static func calculateMaxSteps(provided: Int?, distToKey: Int, distToChest: Int) -> Int {
        if let providedMaxSteps = provided {
            return providedMaxSteps
        }
        return distToKey + distToChest + stepBuffer
    }
    
    /// Проверяет, достаточен ли лимит шагов для достижения ключа и сундука.
    private static func isStepsLimitSufficient(distToKey: Int, distToChest: Int, maxSteps: Int) -> Bool {
        let requiredSteps = distToKey + distToChest
        return requiredSteps <= maxSteps
    }
    
    /// Обрабатывает неудачную попытку генерации.
    private static func handleGenerationFailure(
        roomsCount: Int,
        maxSteps: Int?,
        attempt: Int
    ) -> (grid: [[Room?]], startRoom: Room, keyRoom: Room, chestRoom: Room, maxSteps: Int) {
        if attempt < maxAttempts {
            return generate(roomsCount: roomsCount, maxSteps: maxSteps, attempt: attempt + 1)
        } else {
            fatalError("""
                Failed to generate valid world after \(maxAttempts) attempts.
                Try different number of rooms or check generation logic.
                """)
        }
    }
}
