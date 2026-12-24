// SPDX-License-Identifier: Apache-2.0

// SwiftUI/Buttons (docs/spec/SwiftUI/Buttons.md): button roles, styles, border shapes and control sizes.

import Foundation
internal import NashiRuntime

private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type, file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

public struct ButtonRole: Equatable, Sendable {
    private let identifier: Int
    public static var cancel: ButtonRole { nashiUnimplemented("ButtonRole.cancel") }
    public static var destructive: ButtonRole { nashiUnimplemented("ButtonRole.destructive") }
    public static var close: ButtonRole { nashiUnimplemented("ButtonRole.close") }
    public static var confirm: ButtonRole { nashiUnimplemented("ButtonRole.confirm") }
}

public struct ButtonBorderShape: Equatable, Sendable {
    private let identifier: Int
    public static var automatic: ButtonBorderShape { nashiUnimplemented("ButtonBorderShape.automatic") }
    public static var capsule: ButtonBorderShape { nashiUnimplemented("ButtonBorderShape.capsule") }
    public static var circle: ButtonBorderShape { nashiUnimplemented("ButtonBorderShape.circle") }
    public static var roundedRectangle: ButtonBorderShape { nashiUnimplemented("ButtonBorderShape.roundedRectangle") }
    public static func roundedRectangle(radius: CGFloat) -> ButtonBorderShape { nashiUnimplemented("ButtonBorderShape.roundedRectangle(radius:)") }
}

public enum ControlSize: CaseIterable, Comparable, Hashable, Sendable {
    public static var allCases: [ControlSize] { nashiUnimplemented("ControlSize.allCases") }
    case mini
    case small
    case regular
    case large
    case extraLarge
}

public extension EnvironmentValues {
    var controlSize: ControlSize {
        get { nashiUnimplemented("EnvironmentValues.controlSize") }
        set { nashiUnimplemented("EnvironmentValues.controlSize") }
    }
}

@MainActor @preconcurrency public protocol ButtonStyle {
    associatedtype Body : View
    @ViewBuilder @MainActor @preconcurrency func makeBody(configuration: Self.Configuration) -> Self.Body
    typealias Configuration = ButtonStyleConfiguration
}

public struct ButtonStyleConfiguration {
    @MainActor @preconcurrency public struct Label: View {
        public var body: some View { nashiUnimplemented("ButtonStyleConfiguration.Label.body", returning: EmptyView.self) }
    }
    public let label: ButtonStyleConfiguration.Label
    public let isPressed: Bool
    public let role: ButtonRole?
}

@MainActor @preconcurrency public protocol PrimitiveButtonStyle {
    associatedtype Body : View
    @ViewBuilder @MainActor @preconcurrency func makeBody(configuration: Self.Configuration) -> Self.Body
    typealias Configuration = PrimitiveButtonStyleConfiguration
}

public struct PrimitiveButtonStyleConfiguration {
    @MainActor @preconcurrency public struct Label: View {
        public var body: some View { nashiUnimplemented("PrimitiveButtonStyleConfiguration.Label.body", returning: EmptyView.self) }
    }
    public let label: PrimitiveButtonStyleConfiguration.Label
    public let role: ButtonRole?
    public func trigger() { nashiUnimplemented("PrimitiveButtonStyleConfiguration.trigger()") }
}

public nonisolated struct DefaultButtonStyle: PrimitiveButtonStyle {
    public nonisolated init() { nashiUnimplemented("DefaultButtonStyle.init()") }
    public nonisolated func makeBody(configuration: DefaultButtonStyle.Configuration) -> some View { nashiUnimplemented("DefaultButtonStyle.makeBody(configuration:)", returning: EmptyView.self) }
}

public nonisolated struct PlainButtonStyle: PrimitiveButtonStyle {
    public nonisolated init() { nashiUnimplemented("PlainButtonStyle.init()") }
    public nonisolated func makeBody(configuration: PlainButtonStyle.Configuration) -> some View { nashiUnimplemented("PlainButtonStyle.makeBody(configuration:)", returning: EmptyView.self) }
}

public nonisolated struct BorderlessButtonStyle: PrimitiveButtonStyle {
    public nonisolated init() { nashiUnimplemented("BorderlessButtonStyle.init()") }
    public nonisolated func makeBody(configuration: BorderlessButtonStyle.Configuration) -> some View { nashiUnimplemented("BorderlessButtonStyle.makeBody(configuration:)", returning: EmptyView.self) }
}

public nonisolated struct BorderedButtonStyle: PrimitiveButtonStyle {
    public nonisolated init() { nashiUnimplemented("BorderedButtonStyle.init()") }
    public nonisolated func makeBody(configuration: BorderedButtonStyle.Configuration) -> some View { nashiUnimplemented("BorderedButtonStyle.makeBody(configuration:)", returning: EmptyView.self) }
}

public nonisolated struct BorderedProminentButtonStyle: PrimitiveButtonStyle {
    public nonisolated init() { nashiUnimplemented("BorderedProminentButtonStyle.init()") }
    public nonisolated func makeBody(configuration: BorderedProminentButtonStyle.Configuration) -> some View { nashiUnimplemented("BorderedProminentButtonStyle.makeBody(configuration:)", returning: EmptyView.self) }
}

public extension PrimitiveButtonStyle where Self == DefaultButtonStyle {
    nonisolated static var automatic: DefaultButtonStyle { nashiUnimplemented("PrimitiveButtonStyle.automatic") }
}

public extension PrimitiveButtonStyle where Self == PlainButtonStyle {
    @MainActor @preconcurrency static var plain: PlainButtonStyle { nashiUnimplemented("PrimitiveButtonStyle.plain") }
}

public extension PrimitiveButtonStyle where Self == BorderlessButtonStyle {
    nonisolated static var borderless: BorderlessButtonStyle { nashiUnimplemented("PrimitiveButtonStyle.borderless") }
}

public extension PrimitiveButtonStyle where Self == BorderedButtonStyle {
    nonisolated static var bordered: BorderedButtonStyle { nashiUnimplemented("PrimitiveButtonStyle.bordered") }
}

public extension PrimitiveButtonStyle where Self == BorderedProminentButtonStyle {
    nonisolated static var borderedProminent: BorderedProminentButtonStyle { nashiUnimplemented("PrimitiveButtonStyle.borderedProminent") }
}

public extension Button {
    @preconcurrency nonisolated init(role: ButtonRole?, action: @escaping @MainActor () -> Void, @ViewBuilder label: () -> Label) { nashiUnimplemented("Button.init(role:action:label:)") }
}

public extension Button where Label == Text {
    @preconcurrency nonisolated init(_ titleKey: LocalizedStringKey, action: @escaping @MainActor () -> Void) { nashiUnimplemented("Button.init(_:action:)") }
    @_disfavoredOverload @preconcurrency nonisolated init<S>(_ title: S, action: @escaping @MainActor () -> Void) where S : StringProtocol { nashiUnimplemented("Button.init(_:action:)") }
    @preconcurrency nonisolated init(_ titleKey: LocalizedStringKey, role: ButtonRole?, action: @escaping @MainActor () -> Void) { nashiUnimplemented("Button.init(_:role:action:)") }
    @_disfavoredOverload @preconcurrency nonisolated init<S>(_ title: S, role: ButtonRole?, action: @escaping @MainActor () -> Void) where S : StringProtocol { nashiUnimplemented("Button.init(_:role:action:)") }
}

public extension Button where Label == PrimitiveButtonStyleConfiguration.Label {
    nonisolated init(_ configuration: PrimitiveButtonStyleConfiguration) { nashiUnimplemented("Button.init(_:)") }
}

public extension View {
    nonisolated func buttonStyle<S>(_ style: S) -> some View where S : ButtonStyle { nashiUnimplemented("View.buttonStyle(_:)", returning: Self.self) }
    nonisolated func buttonStyle<S>(_ style: S) -> some View where S : PrimitiveButtonStyle { nashiUnimplemented("View.buttonStyle(_:)", returning: Self.self) }
    nonisolated func buttonBorderShape(_ shape: ButtonBorderShape) -> some View { nashiUnimplemented("View.buttonBorderShape(_:)", returning: Self.self) }
    nonisolated func controlSize(_ controlSize: ControlSize) -> some View { nashiUnimplemented("View.controlSize(_:)", returning: Self.self) }
}
