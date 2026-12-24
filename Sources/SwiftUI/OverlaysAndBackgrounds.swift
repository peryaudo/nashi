// SPDX-License-Identifier: Apache-2.0

// Forms of overlay and background: docs/spec/SwiftUI/OverlaysAndBackgrounds.md.

internal import NashiRuntime

public extension View {
    nonisolated func overlay<V>(alignment: Alignment = .center, @ViewBuilder content: () -> V) -> some View where V : View { nashiUnimplemented("View.overlay(alignment:content:)") }
    nonisolated func overlay<S, T>(_ style: S, in shape: T, fillStyle: FillStyle = FillStyle()) -> some View where S : ShapeStyle, T : Shape { nashiUnimplemented("View.overlay(_:in:fillStyle:)") }
    nonisolated func background(ignoresSafeAreaEdges edges: Edge.Set = .all) -> some View { nashiUnimplemented("View.background(ignoresSafeAreaEdges:)") }
    nonisolated func background<S, T>(_ style: S, in shape: T, fillStyle: FillStyle = FillStyle()) -> some View where S : ShapeStyle, T : Shape { nashiUnimplemented("View.background(_:in:fillStyle:)") }
    nonisolated func background<S, T>(_ style: S, in shape: T, fillStyle: FillStyle = FillStyle()) -> some View where S : ShapeStyle, T : InsettableShape { nashiUnimplemented("View.background(_:in:fillStyle:)") }
    nonisolated func background<S>(in shape: S, fillStyle: FillStyle = FillStyle()) -> some View where S : Shape { nashiUnimplemented("View.background(in:fillStyle:)") }
    nonisolated func background<S>(in shape: S, fillStyle: FillStyle = FillStyle()) -> some View where S : InsettableShape { nashiUnimplemented("View.background(in:fillStyle:)") }
}
