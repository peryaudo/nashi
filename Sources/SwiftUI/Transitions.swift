// SPDX-License-Identifier: Apache-2.0

// Spec memo: docs/spec/SwiftUI/Transitions.md.

import CoreGraphics
import Foundation
internal import NashiRuntime

// Give a declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

@frozen public struct AnyTransition {
    public nonisolated(unsafe) static let opacity: AnyTransition = nashiUnimplemented("AnyTransition.opacity", returning: AnyTransition.self)

    public static var slide: AnyTransition { nashiUnimplemented("AnyTransition.slide", returning: AnyTransition.self) }

    public static var scale: AnyTransition { nashiUnimplemented("AnyTransition.scale", returning: AnyTransition.self) }

    public static func scale(scale: CGFloat, anchor: UnitPoint = .center) -> AnyTransition {
        nashiUnimplemented("AnyTransition.scale(scale:anchor:)", returning: AnyTransition.self)
    }

    public static func move(edge: Edge) -> AnyTransition {
        nashiUnimplemented("AnyTransition.move(edge:)", returning: AnyTransition.self)
    }

    public static func push(from edge: Edge) -> AnyTransition {
        nashiUnimplemented("AnyTransition.push(from:)", returning: AnyTransition.self)
    }

    public static func asymmetric(insertion: AnyTransition, removal: AnyTransition) -> AnyTransition {
        nashiUnimplemented("AnyTransition.asymmetric(insertion:removal:)", returning: AnyTransition.self)
    }

    public func combined(with other: AnyTransition) -> AnyTransition {
        nashiUnimplemented("AnyTransition.combined(with:)", returning: AnyTransition.self)
    }
}

@available(*, unavailable)
extension AnyTransition: Sendable {}

public extension View {
    nonisolated func transition(_ t: AnyTransition) -> some View {
        return nashiUnimplemented("View.transition(_:)", returning: EmptyView.self)
    }
}
