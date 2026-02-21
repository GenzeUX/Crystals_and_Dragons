import Foundation

/// Ошибки, возникающие в процессе игры.
enum GameError: String, Error {
    /// Игра уже завершена (победа или смерть)
    case gameAlreadyOver = "Game is already over."
    
    /// Попытка перемещения в направлении, где нет двери
    case cannotGoThatWay = "You can't go that way."
    
    /// Действие в тёмной комнате без источника света
    case tooDark = "You can't do that in the dark!"
    
    /// Попытка открыть сундук в комнате, где его нет
    case noChestHere = "There is no chest here."
    
    /// Попытка открыть сундук без ключа
    case noKey = "You don't have the key."
    
    /// Сообщение об ошибке
    var message: String { rawValue }
}
