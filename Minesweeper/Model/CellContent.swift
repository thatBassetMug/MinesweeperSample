enum HiddenContent: Equatable {
    case empty
    case question
    case flag
    
    var description: String {
        switch self {
        case .empty: " "
        case .question: "?"
        case .flag: "🚩"
        }
    }
}

enum RevealedContent: Equatable {
    case empty
    case clue(Int)
    case mine
    
    var description: String {
        switch self {
        case .empty: " "
        case .clue(let clue): String(clue)
        case .mine: "💣"
        }
    }
}
