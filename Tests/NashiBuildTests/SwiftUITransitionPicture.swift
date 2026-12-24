// SPDX-License-Identifier: Apache-2.0
// Transitions held half way, for the picture of a session (docs/spec/SwiftUI/Transitions.md).
import SwiftUI
import UIKit

/// An animation that stays half way.
private struct Halfway: CustomAnimation {
    nonisolated func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        var half = value
        half.scale(by: 0.5)
        return half
    }
}

/// A row 60 points high whose content stands 150 points in.
private struct Row<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            content()
        }
        .padding(.leading, 150)
        .frame(width: 402, height: 60, alignment: .topLeading)
    }
}

private func block(_ text: String, _ color: UIColor) -> some View {
    Text(text).foregroundStyle(Color(UIColor.black)).frame(width: 200, height: 40).background(Color(color))
}

private struct Rows: View {
    @State private var changed = false
    @State private var alone = false
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Row { if changed { block("Fades", .red).transition(.opacity) } }
            Row { if changed { block("Moves", .green).transition(.move(edge: .leading)) } }
            Row { if changed { block("Scales", .cyan).transition(.scale) } }
            Row { if changed { block("Pushed", .orange).transition(.push(from: .bottom)) } }
            Row { if !changed { block("Leaves", .magenta).transition(.move(edge: .trailing)) } }
            Row { if changed { block("Slides", .yellow).transition(.asymmetric(insertion: .slide, removal: .opacity).combined(with: .opacity)) } }
            Row {
                Color(UIColor.gray).frame(width: 200, height: 40)
                    .overlay { if !changed { block("Over", .blue).transition(.move(edge: .trailing)) } }
            }
            // Removed by the animation of a modifier inside what draws it as it leaves.
            Row {
                Group { if !alone { block("Alone", .red).transition(.move(edge: .trailing)) } }
                    .animation(Animation(Halfway()), value: alone)
            }
            // Modifiers around the condition stay around the view that leaves.
            Row { Group { if !changed { block("Faint", .blue).transition(.move(edge: .trailing)) } }.opacity(0.5) }
            Row { Group { if !changed { block("Small", .green).transition(.move(edge: .leading)) } }.scaleEffect(0.5) }
        }
        .padding(.top, 100)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(UIColor.white))
        .ignoresSafeArea()
        .onAppear {
            alone = true
            withAnimation(Animation(Halfway())) { changed = true }
        }
    }
}

@main private struct TransitionPictureApp: App {
    var body: some Scene { WindowGroup { Rows() } }
}
