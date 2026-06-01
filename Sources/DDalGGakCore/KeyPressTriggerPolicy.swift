public struct KeyPressTriggerPolicy: Sendable, Equatable {
    public init() {}

    public func shouldPlay(for event: KeyPressEvent) -> Bool {
        if event.isAutoRepeat {
            return false
        }

        switch event.phase {
        case .pressed, .modifierPressed:
            return true
        case .repeated, .released:
            return false
        }
    }
}
