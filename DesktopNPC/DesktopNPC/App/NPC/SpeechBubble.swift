import SwiftUI

/// A small rounded speech bubble with a little pointed tail,
/// shown above the NPC when it has something to say.
struct SpeechBubble: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .medium))
            .foregroundColor(.black)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: 170)
            .fixedSize(horizontal: false, vertical: true)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
            )
            .overlay(
                BubbleTail()
                    .fill(Color.white)
                    .frame(width: 14, height: 8),
                alignment: .bottom
            )
            .offset(y: 4) // nudges the tail to visually touch the otter below
    }
}

/// Small downward-pointing triangle for the speech bubble's tail.
private struct BubbleTail: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
