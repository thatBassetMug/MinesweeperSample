import SwiftUI

@Observable
final class Cell {
    private(set) var isHidden: Bool = true
    private(set) var hiddenContent: HiddenContent = .empty
    private(set) var revealedContent: RevealedContent = .empty
    private(set) var clueCount: Int = 0
    
    func reveal() {
        isHidden = false
    }
    
    func setHiddenContent(to content: HiddenContent) {
        self.hiddenContent = content
    }
    
    func setRevealedContent(to content: RevealedContent) {
        self.revealedContent = content
    }
}
