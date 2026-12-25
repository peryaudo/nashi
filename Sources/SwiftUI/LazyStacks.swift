// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
import CoreGraphics
internal import NashiRuntime

public struct PinnedScrollableViews: OptionSet, Sendable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }
    public static var sectionHeaders: PinnedScrollableViews { nashiUnimplemented("PinnedScrollableViews.sectionHeaders") }
    public static var sectionFooters: PinnedScrollableViews { nashiUnimplemented("PinnedScrollableViews.sectionFooters") }
}

public nonisolated struct LazyVStack<Content> where Content : View {
    internal let alignment: HorizontalAlignment
    internal let content: Content
    internal let spacing: CGFloat?
    public nonisolated init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, pinnedViews: PinnedScrollableViews = .init(), @ViewBuilder content: () -> Content) {
        if !pinnedViews.isEmpty { nashiUnimplemented("LazyVStack.init(pinnedViews:)") }
        self.alignment = alignment
        self.content = content()
        self.spacing = spacing
    }
}

extension LazyVStack: View {}

extension LazyVStack: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let child = dividerAxis.$value.withValue(false) {
            stackAxis.$value.withValue(false) {
                EvaluationContext.overlaysContent.withValue(false) {
                    engine.build(content, node: node.child(0), environment: environment, revision: revision)
                }
            }
        }
        return stackLayout(child.members ?? [child], axis: false, spacing: spacing, alignment: Alignment(horizontal: alignment, vertical: .center),
                           environment: environment, isLazy: true)
    }
}
