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
        // Everything else of the content's layout stays. A spacer and a list's lazy rows lay
        // themselves out past `sizing` and `draw`.
        func fixed(_ layout: ViewLayout) -> ViewLayout {
            guard !layout.spacer, layout.listEntries == nil, layout.deferredRow == nil else {
                nashiUnimplemented("View.fixedSize(horizontal:vertical:)")
            }
            var result = layout
            result.sizing = { layout.size(proposed($0)) }
            result.draw = { layout.draw($0, proposed($1)) }
            return result
        }
        guard let members = child.members, members.count > 1 else {
            var result = fixed(child)
            result.members = child.members?.map(fixed)
            return result
        }
        let modified = members.map(fixed)
        let axis = EvaluationContext.overlaysContent.value ? nil : stackAxis.value ?? false
        var result = stackLayout(modified, axis: axis, spacing: nil, alignment: .center, environment: environment)
        result.members = modified
        return result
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
