import AppKit

/// Persists the NPC's last on-screen position between launches.
enum NPCPositionStore {
    private static let key = "npc.window.position"

    static func savePosition(_ point: NSPoint) {
        let dict = ["x": point.x, "y": point.y]
        UserDefaults.standard.set(dict, forKey: key)
    }

    static func loadPosition() -> NSPoint? {
        guard let dict = UserDefaults.standard.dictionary(forKey: key),
              let x = dict["x"] as? Double,
              let y = dict["y"] as? Double else {
            return nil
        }
        return NSPoint(x: x, y: y)
    }
}
