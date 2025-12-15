import Foundation
import Combine
import UIKit

class InputTracker: ObservableObject {
    @Published var displayText = ""
    private(set) var isActive = false
    
    private lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        return formatter
    }()
    
    func start() {
        isActive = true
        let message = "=== Testing Started ==="
        DispatchQueue.main.async {
            self.displayText = message + "\n"
        }
    }
    
    func stop() {
        isActive = false
        log("\n=== Testing Stopped ===")
    }
    
    func clear() {
        DispatchQueue.main.async {
            if self.isActive {
                let firstLine = self.displayText.split(separator: "\n", maxSplits: 1, omittingEmptySubsequences: false).first
                if let header = firstLine {
                    self.displayText = String(header) + "\n"
                }
            } else {
                self.displayText = ""
            }
        }
    }
    
    func handlePresses(_ presses: Set<UIPress>) {
        guard isActive else { return }
        
        for press in presses {
            guard let key = press.key else { continue }
            
            // We only care about key down and key up events.
            guard press.phase == .began || press.phase == .ended else { continue }
            
            let timestamp = dateFormatter.string(from: Date())
            let eventType = press.phase == .began ? "DOWN" : "UP"
            let modifiers = formatModifiers(key.modifierFlags)
            let keyName = formatKey(key)
            let scanCode = "KeyCode: \(key.keyCode.rawValue)"
            
            let logString = "\(timestamp) [\(eventType)] \(modifiers)\(keyName) (\(scanCode))"
            log(logString)
        }
    }
    
    private func log(_ message: String) {
        DispatchQueue.main.async {
            self.displayText += message + "\n"
        }
    }
    
    private func formatModifiers(_ flags: UIKeyModifierFlags) -> String {
        var result = ""
        if flags.contains(.command) { result += "[CMD] " }
        if flags.contains(.shift) { result += "[SHIFT] " }
        if flags.contains(.alternate) { result += "[OPT] " }
        if flags.contains(.control) { result += "[CTRL] " }
        if flags.contains(.alphaShift) { result += "[CAPSLOCK] " }
        return result
    }
    
    private func formatKey(_ key: UIKey) -> String {
        let characters = key.characters
        
        switch characters {
        // Special keys based on UIKeyCommand constants for broader OS compatibility
        case UIKeyCommand.inputUpArrow: return "Up Arrow (↑)"
        case UIKeyCommand.inputDownArrow: return "Down Arrow (↓)"
        case UIKeyCommand.inputLeftArrow: return "Left Arrow (←)"
        case UIKeyCommand.inputRightArrow: return "Right Arrow (→)"
        case UIKeyCommand.inputEscape: return "Escape"
        case UIKeyCommand.inputHome: return "Home"
        case UIKeyCommand.inputEnd: return "End"
        case UIKeyCommand.inputPageUp: return "Page Up"
        case UIKeyCommand.inputPageDown: return "Page Down"
        case UIKeyCommand.inputDelete: return "Delete (Forward)"
        case "\u{8}": return "Backspace" // Corresponds to UIKey.inputBackspace
        
        // Other special characters
        case "\r": return "Enter" // UIKey.inputEnter is "\r"
        case "\t": return "Tab"
        case " ": return "Space"

        default:
            // For printable characters, just show them.
            let safeChars = characters.trimmingCharacters(in: .controlCharacters)
            if safeChars.isEmpty {
                let hexValues = characters.unicodeScalars.map { String($0.value, radix: 16) }.joined(separator: " ")
                return "Unprintable (hex: \(hexValues))"
            } else {
                return "'\(safeChars)'"
            }
        }
    }
}
