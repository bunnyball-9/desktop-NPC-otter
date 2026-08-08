import SwiftUI

struct NPCView: View {
    @ObservedObject var controller: NPCController
    @State private var isDragging = false
    weak var settingsOpener: SettingsOpener?

        func openSettings() {
            settingsOpener?.openSettings()
        }

    var body: some View {
        ZStack(alignment: .bottom) {
            if let message = controller.currentMessage {
                SpeechBubble(text: message)
                    .offset(y: -78)
                    .transition(.scale(scale: 0.85).combined(with: .opacity))
                    .zIndex(1)
            }
            

            Image("otter")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 72, height: 72)
                .scaleEffect(x: controller.facingRight ? 1 : -1, y: 1)
                .opacity(controller.state == .sleeping ? 0.7 : 1.0)
                .scaleEffect(isDragging ? 1.08 : (controller.state == .sleeping ? 0.95 : 1.0))
                .padding(.bottom, 24)
        }
        .frame(width: 220, height: 240)
        .contentShape(Rectangle())
        .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isDragging)
        .animation(.easeInOut(duration: 0.4), value: controller.state)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: controller.currentMessage)
        .gesture(
            DragGesture(coordinateSpace: .global)
                .onChanged { value in
                    isDragging = true
                    controller.userDidInteract()
                    moveWindow(by: value.translation)
                }
                .onEnded { _ in
                    isDragging = false
                    NPCPositionStore.savePosition(currentWindowOrigin())
                }
        )
        .onTapGesture {
            controller.reactToClick()
        }
        .contextMenu {
            Button("Talk") { controller.talk() }
            Button("Pet") { controller.pet() }
            Divider()
            Button("Settings...") { controller.openSettings() }
            Divider()
            Button("Sleep") { controller.forceSleep() }
            Divider()
            Button("Quit") { controller.quitApp() }
        }
    }

    private func moveWindow(by translation: CGSize) {
        guard let window = NSApplication.shared.windows.first(where: { $0 is NSPanel }) else { return }
        var origin = window.frame.origin
        origin.x += translation.width
        origin.y -= translation.height
        window.setFrameOrigin(origin)
    }

    private func currentWindowOrigin() -> NSPoint {
        NSApplication.shared.windows.first(where: { $0 is NSPanel })?.frame.origin ?? .zero
    }
}
