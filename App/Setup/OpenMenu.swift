import UIKit

/// The phone's own menu of the apps that open a file. SwiftUI can only show the longer one for sharing.
@MainActor
enum OpenMenu {
    /// Has to stay around for as long as the menu is open.
    private static var menu: UIDocumentInteractionController?

    /// False when no app opens it.
    static func show(for file: URL) -> Bool {
        guard var top = UIApplication.shared.connectedScenes.compactMap({ ($0 as? UIWindowScene)?.keyWindow?.rootViewController }).first else { return false }
        while let next = top.presentedViewController { top = next }
        let menu = UIDocumentInteractionController(url: file)
        self.menu = menu
        return menu.presentOpenInMenu(from: top.view.bounds, in: top.view, animated: true)
    }
}
