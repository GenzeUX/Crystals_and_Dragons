import Foundation

/// Представление консольного интерфейса.
/// Отвечает за ввод и вывод данных в консоли.
struct ConsoleView {
    
    /// Выводит сообщение в консоль.
    /// - Parameter message: Текст для вывода.
    static func printMessage(_ message: String) {
        print(message)
    }
    
    /// Читает команду из консоли.
    /// - Returns: Введённая строка (пустая строка, если ввод не удался).
    static func readCommand() -> String {
        print("> ", terminator: "")
        return readLine() ?? ""
    }
}
