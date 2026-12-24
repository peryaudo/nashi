// SPDX-License-Identifier: Apache-2.0

// View.fixedSize, which the frames of docs/spec/SwiftUI/ShapeKinds.md use.
import Foundation
internal import NashiRuntime

private nonisolated struct FixedSizeView<Content: View>: View, LayoutView {
    let content: Content
    let horizontal: Bool
    let vertical: Bool
    var body: Never { nashiUnimplemented("PrimitiveView.body") }
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        // A fixed dimension is proposed to the content as unspecified.
        func proposed(_ offer: CGSize) -> CGSize {
            CGSize(width: horizontal ? .nan : offer.width, height: vertical ? .nan : offer.height)
        }
        return ViewLayout(count: child.count, sizing: { child.size(proposed($0)) },
                          draw: { child.render(in: $0, proposal: proposed($1)) })
    }
}

public extension View {
    nonisolated func fixedSize() -> some View {
        FixedSizeView(content: self, horizontal: true, vertical: true)
    }
    nonisolated func fixedSize(horizontal: Bool, vertical: Bool) -> some View {
        FixedSizeView(content: self, horizontal: horizontal, vertical: vertical)
    }
}
