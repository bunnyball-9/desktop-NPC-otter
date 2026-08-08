import SwiftUI

/// A simple hand-drawn otter character built from basic shapes.
/// This is a placeholder in place of a real sprite/artwork —
/// designed so it can later be swapped for an actual sprite sheet
/// without changing anything outside this file.
struct OtterView: View {
    var state: NPCState
    var facingRight: Bool

    private var isAsleep: Bool { state == .sleeping }

    var body: some View {
        ZStack {
            // Tail — a curved capsule behind the body
            Capsule()
                .fill(furColor)
                .frame(width: 34, height: 14)
                .rotationEffect(.degrees(35))
                .offset(x: -22, y: 14)

            // Body
            Ellipse()
                .fill(furColor)
                .frame(width: 58, height: 42)
                .offset(y: 10)

            // Belly patch (lighter fur)
            Ellipse()
                .fill(bellyColor)
                .frame(width: 34, height: 26)
                .offset(y: 16)

            // Head
            Circle()
                .fill(furColor)
                .frame(width: 40, height: 40)
                .offset(y: -14)

            // Ears
            HStack(spacing: 22) {
                Circle().fill(furColor).frame(width: 10, height: 10)
                Circle().fill(furColor).frame(width: 10, height: 10)
            }
            .offset(y: -32)

            // Face (eyes + nose)
            faceView
                .offset(y: -14)
        }
        .frame(width: 90, height: 90)
        .scaleEffect(x: facingRight ? 1 : -1, y: 1) // flip whole otter to face travel direction
    }

    @ViewBuilder
    private var faceView: some View {
        if isAsleep {
            // Closed eyes: two small curved lines
            HStack(spacing: 10) {
                Capsule().fill(Color.black).frame(width: 7, height: 2)
                Capsule().fill(Color.black).frame(width: 7, height: 2)
            }
            .offset(y: -2)
        } else {
            VStack(spacing: 3) {
                HStack(spacing: 10) {
                    Circle().fill(Color.black).frame(width: 5, height: 5)
                    Circle().fill(Color.black).frame(width: 5, height: 5)
                }
                // Nose
                Circle().fill(Color.black.opacity(0.8)).frame(width: 4, height: 4)
            }
            .offset(y: -3)
        }
    }

    private var furColor: Color {
        switch state {
        case .sleeping: return Color(red: 0.55, green: 0.42, blue: 0.32).opacity(0.75)
        default: return Color(red: 0.62, green: 0.47, blue: 0.35)
        }
    }

    private var bellyColor: Color {
        Color(red: 0.85, green: 0.75, blue: 0.6)
    }
}
