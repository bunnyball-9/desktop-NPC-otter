import AppKit
import Combine

final class NPCController: ObservableObject {

    @Published var state: NPCState = .idle
    @Published var facingRight: Bool = true
    @Published var currentMessage: String? = nil

    weak var window: NSPanel?
    weak var settingsOpener: SettingsOpener?

    private var timer: Timer?
    private var idleStartTime: Date = Date()
    private var walkTarget: CGFloat = 0
    private var messageWorkItem: DispatchWorkItem?

    private let walkSpeed: CGFloat = 1.5
    private let tickInterval: TimeInterval = 0.03
    private let idleBeforeSleep: TimeInterval = 20
    private let idleBeforeWalkMin: TimeInterval = 4
    private let idleBeforeWalkMax: TimeInterval = 10

    private var nextWalkDelay: TimeInterval = 5

    let personality = NPCPersonality()
    private let claudeService = ClaudeService()

    // MARK: - Placeholder dialogue (fallback if Claude fails)

    private let clickReactionPhrases = [
        "Hey!", "Hi there!", "*wiggles*", "Boop!", "Yes?"
    ]
    private let petPhrases = [
        "That feels nice~", "*happy otter noises*", "More pets please!", "You're the best."
    ]
    private let talkPlaceholderPhrases = [
        "I can't really talk yet...",
        "My brain's not hooked up yet — soon!",
        "Ask me again once I'm smarter."
    ]

    // MARK: - Lifecycle

    func start(window: NSPanel) {
        self.window = window
        idleStartTime = Date()
        nextWalkDelay = TimeInterval.random(in: idleBeforeWalkMin...idleBeforeWalkMax)

        timer = Timer.scheduledTimer(withTimeInterval: tickInterval, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func userDidInteract() {
        idleStartTime = Date()
        if state == .sleeping {
            state = .idle
        }
    }

    // MARK: - Speech bubble

    func say(_ text: String, duration: TimeInterval = 3.0) {
        messageWorkItem?.cancel()
        currentMessage = text

        let workItem = DispatchWorkItem { [weak self] in
            self?.currentMessage = nil
        }
        messageWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + duration, execute: workItem)
    }

    // MARK: - User actions

    func reactToClick() {
        userDidInteract()
        if state == .sleeping {
            wakeUp()
            say("*yawn* ...morning?")
            return
        }
        say(clickReactionPhrases.randomElement() ?? "Hi!")
    }

    func pet() {
        userDidInteract()
        if state == .sleeping { wakeUp() }
        say("...")
        Task { await requestLine(action: "The user is petting you affectionately.") }
    }

    func talk() {
        userDidInteract()
        if state == .sleeping { wakeUp() }
        say("...") // quick "thinking" placeholder while we wait
        Task { await requestLine(action: "The user wants to have a conversation with you.") }
    }

    @MainActor
    private func requestLine(action: String) async {
        let prompt = PromptBuilder.build(action: action, personality: personality, npcState: state)

        do {
            let line = try await claudeService.generateLine(prompt: prompt)
            say(line)
        } catch ClaudeServiceError.missingAPIKey {
            say(talkPlaceholderPhrases.randomElement() ?? "I need an API key set up in Settings first!")
        } catch {
                say(talkPlaceholderPhrases.randomElement() ?? "Hmm, having trouble thinking right now.")
            }
    }

    func forceSleep() {
        messageWorkItem?.cancel()
        currentMessage = nil
        state = .sleeping
    }

    func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    func wakeUp() {
        guard state == .sleeping else { return }
        state = .idle
        idleStartTime = Date()
        nextWalkDelay = TimeInterval.random(in: idleBeforeWalkMin...idleBeforeWalkMax)
    }

    func openSettings() {
        settingsOpener?.openSettings()
    }

    // MARK: - Tick loop (unchanged from Phase 2)

    private func tick() {
        switch state {
        case .idle: handleIdleTick()
        case .walking: handleWalkingTick()
        case .sleeping: break
        default: break
        }
    }

    private func handleIdleTick() {
        let idleDuration = Date().timeIntervalSince(idleStartTime)
        if idleDuration > idleBeforeSleep {
            state = .sleeping
            return
        }
        if idleDuration > nextWalkDelay {
            beginWalking()
        }
    }

    private func beginWalking() {
        guard let window = window, let screen = NSScreen.main else { return }
        let currentX = window.frame.origin.x
        let screenMinX = screen.visibleFrame.minX
        let screenMaxX = screen.visibleFrame.maxX - window.frame.width

        walkTarget = CGFloat.random(in: screenMinX...screenMaxX)
        facingRight = walkTarget > currentX
        state = .walking
    }

    private func handleWalkingTick() {
        guard let window = window else { return }
        var origin = window.frame.origin
        let distance = walkTarget - origin.x

        if abs(distance) < walkSpeed {
            origin.x = walkTarget
            window.setFrameOrigin(origin)
            NPCPositionStore.savePosition(origin)
            state = .idle
            idleStartTime = Date()
            nextWalkDelay = TimeInterval.random(in: idleBeforeWalkMin...idleBeforeWalkMax)
            return
        }

        origin.x += distance > 0 ? walkSpeed : -walkSpeed
        window.setFrameOrigin(origin)
    }
}

protocol SettingsOpener: AnyObject {
    func openSettings()
}
