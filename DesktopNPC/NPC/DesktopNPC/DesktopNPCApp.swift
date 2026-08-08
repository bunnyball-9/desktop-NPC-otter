import SwiftUI

@main
struct DesktopNPCApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // We use Settings{} as an empty placeholder scene.
        // The actual NPC window is created manually in AppDelegate,
        // NOT through SwiftUI's default WindowGroup, because WindowGroup
        // gives us a normal titled window we don't want.
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var npcWindowController: NPCWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide from the Dock and force-quit menu isn't needed yet —
        // we'll keep a Dock icon for now so you can quit easily during dev.
        // (We'll revisit turning this into a pure "accessory" app later.)

        npcWindowController = NPCWindowController()
        npcWindowController?.showWindow()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false // don't quit the app if the NPC window somehow closes
    }
}
