import Foundation

/// Состояние игровой сессии.
/// Хранит флаги завершения игры и предоставляет методы для их изменения.
final class GameState {
    
    // MARK: - Свойства
    
    /// Флаг окончания игры (смерть игрока).
    private(set) var isGameOver = false
    
    /// Флаг победы (сундук открыт).
    private(set) var isVictory = false
    
    // MARK: - Публичные методы
    
    /// Завершить игру поражением.
    func setGameOver() {
        isGameOver = true
    }
    
    /// Завершить игру победой.
    func setVictory() {
        isVictory = true
    }
}
