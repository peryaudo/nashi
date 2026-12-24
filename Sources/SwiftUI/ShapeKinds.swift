// SPDX-License-Identifier: Apache-2.0

// Circle, Ellipse, Capsule, UnevenRoundedRectangle and the stroke forms: docs/spec/SwiftUI/ShapeKinds.md.
import Foundation
internal import NashiRuntime

private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

@frozen public nonisolated struct Circle: BitwiseCopyable, InsettableShape, Sendable {
    public init() { nashiUnimplemented("Circle.init()") }
    public nonisolated func path(in rect: CGRect) -> Path { nashiUnimplemented("Circle.path(in:)") }
    public nonisolated func inset(by amount: CGFloat) -> some InsettableShape {
        nashiUnimplemented("Circle.inset(by:)", returning: Rectangle.self)
    }
}

@frozen public nonisolated struct Ellipse: BitwiseCopyable, InsettableShape, Sendable {
    public init() { nashiUnimplemented("Ellipse.init()") }
    public nonisolated func path(in rect: CGRect) -> Path { nashiUnimplemented("Ellipse.path(in:)") }
    public nonisolated func inset(by amount: CGFloat) -> some InsettableShape {
        nashiUnimplemented("Ellipse.inset(by:)", returning: Rectangle.self)
    }
}

@frozen public nonisolated struct Capsule: InsettableShape, Sendable {
    public var style: RoundedCornerStyle
    public init(style: RoundedCornerStyle = .continuous) { nashiUnimplemented("Capsule.init(style:)") }
    public nonisolated func path(in rect: CGRect) -> Path { nashiUnimplemented("Capsule.path(in:)") }
    public nonisolated func inset(by amount: CGFloat) -> some InsettableShape {
        nashiUnimplemented("Capsule.inset(by:)", returning: Rectangle.self)
    }
}

@frozen public struct RectangleCornerRadii: Animatable, BitwiseCopyable, Equatable, Sendable {
    public var topLeading: CGFloat
    public var bottomLeading: CGFloat
    public var bottomTrailing: CGFloat
    public var topTrailing: CGFloat
    public init(topLeading: CGFloat = 0, bottomLeading: CGFloat = 0, bottomTrailing: CGFloat = 0, topTrailing: CGFloat = 0) {
        nashiUnimplemented("RectangleCornerRadii.init(topLeading:bottomLeading:bottomTrailing:topTrailing:)")
    }
}

@frozen public nonisolated struct UnevenRoundedRectangle: InsettableShape, Sendable {
    public var cornerRadii: RectangleCornerRadii
    public var style: RoundedCornerStyle
    public init(cornerRadii: RectangleCornerRadii, style: RoundedCornerStyle = .continuous) {
        nashiUnimplemented("UnevenRoundedRectangle.init(cornerRadii:style:)")
    }
    public init(topLeadingRadius: CGFloat = 0, bottomLeadingRadius: CGFloat = 0, bottomTrailingRadius: CGFloat = 0, topTrailingRadius: CGFloat = 0, style: RoundedCornerStyle = .continuous) {
        nashiUnimplemented("UnevenRoundedRectangle.init(topLeadingRadius:bottomLeadingRadius:bottomTrailingRadius:topTrailingRadius:style:)")
    }
    public nonisolated func path(in rect: CGRect) -> Path { nashiUnimplemented("UnevenRoundedRectangle.path(in:)") }
    public nonisolated func inset(by amount: CGFloat) -> some InsettableShape {
        nashiUnimplemented("UnevenRoundedRectangle.inset(by:)", returning: Rectangle.self)
    }
}

public extension Path {
    init(ellipseIn rect: CGRect) { nashiUnimplemented("Path.init(ellipseIn:)") }
}

public extension Shape {
    nonisolated func fill(style: FillStyle = FillStyle()) -> some View {
        nashiUnimplemented("Shape.fill(style:)", returning: EmptyView.self)
    }
    nonisolated func stroke<S>(_ content: S, lineWidth: CGFloat = 1) -> some View where S : ShapeStyle {
        nashiUnimplemented("Shape.stroke(_:lineWidth:)", returning: EmptyView.self)
    }
    nonisolated func stroke(style: StrokeStyle) -> some Shape {
        nashiUnimplemented("Shape.stroke(style:)", returning: Path.self)
    }
}

public extension InsettableShape {
    nonisolated func strokeBorder<S>(_ content: S, lineWidth: CGFloat = 1, antialiased: Bool = true) -> some View where S : ShapeStyle {
        nashiUnimplemented("InsettableShape.strokeBorder(_:lineWidth:antialiased:)", returning: EmptyView.self)
    }
    nonisolated func strokeBorder(lineWidth: CGFloat = 1, antialiased: Bool = true) -> some View {
        nashiUnimplemented("InsettableShape.strokeBorder(lineWidth:antialiased:)", returning: EmptyView.self)
    }
    nonisolated func strokeBorder<S>(_ content: S, style: StrokeStyle, antialiased: Bool = true) -> some View where S : ShapeStyle {
        nashiUnimplemented("InsettableShape.strokeBorder(_:style:antialiased:)", returning: EmptyView.self)
    }
    nonisolated func strokeBorder(style: StrokeStyle, antialiased: Bool = true) -> some View {
        nashiUnimplemented("InsettableShape.strokeBorder(style:antialiased:)", returning: EmptyView.self)
    }
}
