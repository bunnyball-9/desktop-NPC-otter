import AppKit
import SwiftUI

final class NPCWindowController: NSWindowController {

    let npcController = NPCController()

    convenience init() {
        let npcSize = CGSize(width: 220, height: 240)

        let panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: npcSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        panel.isMovableByWindowBackground = false
        panel.ignoresMouseEvents = false

        self.init(window: panel)

        let hostingView = NSHostingView(rootView: NPCView(controller: npcController))
        hostingView.frame = NSRect(origin: .zero, size: npcSize)
        panel.contentView = hostingView
    }

    func showWindow() {
        guard let window = window as? NSPanel else { return }

        let savedPosition = NPCPositionStore.loadPosition()
        if let savedPosition = savedPosition {
            window.setFrameOrigin(savedPosition)
        } else if let screen = NSScreen.main {
            let defaultX = screen.visibleFrame.maxX - 200
            let defaultY = screen.visibleFrame.minY + 40
            window.setFrameOrigin(NSPoint(x: defaultX, y: defaultY))
        }

        window.orderFront(nil)
        npcController.start(window: window)
    }
}
