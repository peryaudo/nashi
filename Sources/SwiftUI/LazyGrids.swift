// SPDX-License-Identifier: Apache-2.0

// LazyVGrid, LazyHGrid and GridItem: docs/spec/SwiftUI/LazyGrids.md.

import Foundation
internal import NashiRuntime

public struct GridItem: Equatable, Sendable {
    public enum Size: Equatable, Sendable {
        case fixed(CGFloat)
        case flexible(minimum: CGFloat = 10, maximum: CGFloat = .infinity)
        case adaptive(minimum: CGFloat, maximum: CGFloat = .infinity)
    }

    public var size: GridItem.Size
    public var spacing: CGFloat?
    public var alignment: Alignment?

    public init(_ size: GridItem.Size = .flexible(), spacing: CGFloat? = nil, alignment: Alignment? = nil) {
        nashiUnimplemented("GridItem.init(_:spacing:alignment:)")
    }
}

public nonisolated struct LazyVGrid<Content> where Content : View {
    public nonisolated init(columns: [GridItem], alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil,
                            pinnedViews: PinnedScrollableViews = .init(), @ViewBuilder content: () -> Content) {
        nashiUnimplemented("LazyVGrid.init(columns:alignment:spacing:pinnedViews:content:)")
    }
}

extension LazyVGrid: View {
    public typealias Body = Never
}

public nonisolated struct LazyHGrid<Content> where Content : View {
    public nonisolated init(rows: [GridItem], alignment: VerticalAlignment = .center, spacing: CGFloat? = nil,
                            pinnedViews: PinnedScrollableViews = .init(), @ViewBuilder content: () -> Content) {
        nashiUnimplemented("LazyHGrid.init(rows:alignment:spacing:pinnedViews:content:)")
    }
}

extension LazyHGrid: View {
    public typealias Body = Never
}
