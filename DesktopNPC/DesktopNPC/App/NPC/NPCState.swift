import Foundation

/// All possible behavior states for the NPC.
/// Phase 2 only uses the first three — the rest are placeholders
/// for later phases so the type is ready when we need it.
enum NPCState: String {
    case idle
    case walking
    case sleeping

    // Reserved for later phases:
    case sitting, happy, sad, angry, confused, surprised
    case excited, dancing, talking, followingCursor, observing
}
