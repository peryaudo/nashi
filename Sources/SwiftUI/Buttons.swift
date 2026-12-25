// SPDX-License-Identifier: Apache-2.0

// SwiftUI/Buttons (docs/spec/SwiftUI/Buttons.md): button roles, styles, border shapes and control sizes.

import Foundation
import CoreGraphics
import UIKit
internal import NashiRuntime

private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type, file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

public struct ButtonRole: Equatable, Sendable {
    private let identifier: Int
    public static var cancel: ButtonRole { ButtonRole(identifier: 0) }
    public static var destructive: ButtonRole { ButtonRole(identifier: 1) }
    public static var close: ButtonRole { nashiUnimplemented("ButtonRole.close") }
    public static var confirm: ButtonRole { nashiUnimplemented("ButtonRole.confirm") }
}

public struct ButtonBorderShape: Equatable, Sendable {
    fileprivate enum Kind: Equatable, Sendable {
        case automatic, capsule, circle, roundedRectangle, radius(CGFloat)
    }
    fileprivate let kind: Kind
    public static var automatic: ButtonBorderShape { ButtonBorderShape(kind: .automatic) }
    public static var capsule: ButtonBorderShape { ButtonBorderShape(kind: .capsule) }
    public static var circle: ButtonBorderShape { ButtonBorderShape(kind: .circle) }
    public static var roundedRectangle: ButtonBorderShape { ButtonBorderShape(kind: .roundedRectangle) }
    public static func roundedRectangle(radius: CGFloat) -> ButtonBorderShape { ButtonBorderShape(kind: .radius(radius)) }
}

public enum ControlSize: CaseIterable, Comparable, Hashable, Sendable {
    public static var allCases: [ControlSize] { [.mini, .small, .regular, .large, .extraLarge] }
    case mini
    case small
    case regular
    case large
    case extraLarge
}

private enum ControlSizeKey: EnvironmentKey { static let defaultValue = ControlSize.regular }
private enum ButtonBorderShapeKey: EnvironmentKey { static let defaultValue = ButtonBorderShape.automatic }
private enum ButtonStylesKey: EnvironmentKey { static var defaultValue: ButtonStyleStack { ButtonStyleStack(styles: []) } }
private enum ButtonContentKey: EnvironmentKey { static let defaultValue: ButtonContent? = nil }

/// A custom style as one of the `buttonStyle` modifiers around a view applied it.
private enum AppliedButtonStyle {
    case interactive(any ButtonStyle)
    case primitive(any PrimitiveButtonStyle)

    var style: Any {
        switch self {
        case .interactive(let style): style
        case .primitive(let style): style
        }
    }
}

/// The styles around a view, the innermost last. Equal stacks keep a style's body from running again.
private struct ButtonStyleStack: Equatable {
    var styles: [AppliedButtonStyle]

    static func == (lhs: ButtonStyleStack, rhs: ButtonStyleStack) -> Bool {
        lhs.styles.count == rhs.styles.count
            && zip(lhs.styles, rhs.styles).allSatisfy { equal($0.style, $1.style, structural: true) }
    }
}

/// What content without a foreground style of its own takes in the label of a button.
internal struct ButtonContent: Equatable {
    /// Nil where nothing records it, so that drawing with it traps.
    let drawn: UIColor?
    /// The color of a title; nil for one that keeps the bar's color.
    let text: UIColor?
    /// The member to trap with where such a title is drawn and nothing records its color.
    var unrecordedTitle: String? = nil
    /// Whether symbols and template images keep the bar's colors, as those of a borderless button in
    /// a navigation bar do.
    var keepsBarColors = false
    /// The font of a text or symbol in the label that finds no other; nil leaves it as outside.
    var font: Font? = nil

    var color: UIColor { drawn ?? nashiUnimplemented("View.toolbar(content:)", returning: UIColor.self) }
}

/// Nothing records a list's `NavigationLink` under a style of its own, so one traps.
@MainActor internal func requireDefaultButtonStyle(_ environment: EnvironmentValues) {
    if let style = environment.buttonStyles.styles.last, !(style.style is DefaultButtonStyle) {
        nashiUnimplemented("View.buttonStyle(_:)")
    }
}

/// For a control other than a button, whose other sizes nothing records.
@MainActor internal func requireRegularControlSize(_ environment: EnvironmentValues) {
    guard environment.controlSize == .regular else { nashiUnimplemented("View.controlSize(_:)") }
}

public extension EnvironmentValues {
    var controlSize: ControlSize {
        get { self[ControlSizeKey.self] }
        set { self[ControlSizeKey.self] = newValue }
    }
}

extension EnvironmentValues {
    fileprivate var buttonBorderShape: ButtonBorderShape {
        get { self[ButtonBorderShapeKey.self] }
        set { self[ButtonBorderShapeKey.self] = newValue }
    }
    fileprivate var buttonStyles: ButtonStyleStack {
        get { self[ButtonStylesKey.self] }
        set { self[ButtonStylesKey.self] = newValue }
    }
    /// The color of a symbol or template image that keeps the bar's colors and has no tint: the
    /// label's, whatever the role.
    internal var barIconColor: UIColor {
        var plain = self
        plain.buttonContent = nil
        return plain.foregroundColor()
    }
    /// The color of a template image that takes the bar's color, nil elsewhere. What one takes in a
    /// navigation bar is not recorded; this is what a symbol takes there.
    internal var barTemplateColor: UIColor? {
        guard foregroundPaint == nil, isEnabled, tint == nil, buttonContent?.keepsBarColors == true else { return nil }
        return barIconColor
    }
    internal var buttonContent: ButtonContent? {
        get { self[ButtonContentKey.self] }
        set { self[ButtonContentKey.self] = newValue }
    }
}

@MainActor @preconcurrency public protocol ButtonStyle {
    associatedtype Body : View
    @ViewBuilder @MainActor @preconcurrency func makeBody(configuration: Self.Configuration) -> Self.Body
    typealias Configuration = ButtonStyleConfiguration
}

public struct ButtonStyleConfiguration {
    @MainActor @preconcurrency public struct Label: View {
        fileprivate let content: any View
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
        fileprivate let content: any View
        public var body: some View { nashiUnimplemented("PrimitiveButtonStyleConfiguration.Label.body", returning: EmptyView.self) }
    }
    public let label: PrimitiveButtonStyleConfiguration.Label
    public let role: ButtonRole?
    fileprivate let action: @MainActor () -> Void
    public func trigger() { MainActor.assumeIsolated { action() } }
}

public nonisolated struct DefaultButtonStyle: PrimitiveButtonStyle {
    public nonisolated init() {}
    public nonisolated func makeBody(configuration: DefaultButtonStyle.Configuration) -> some View { Button(configuration).buttonStyle(DefaultButtonStyle()) }
}

public nonisolated struct PlainButtonStyle: PrimitiveButtonStyle {
    public nonisolated init() {}
    public nonisolated func makeBody(configuration: PlainButtonStyle.Configuration) -> some View { Button(configuration).buttonStyle(PlainButtonStyle()) }
}

public nonisolated struct BorderlessButtonStyle: PrimitiveButtonStyle {
    public nonisolated init() {}
    public nonisolated func makeBody(configuration: BorderlessButtonStyle.Configuration) -> some View { Button(configuration).buttonStyle(BorderlessButtonStyle()) }
}

public nonisolated struct BorderedButtonStyle: PrimitiveButtonStyle {
    public nonisolated init() {}
    public nonisolated func makeBody(configuration: BorderedButtonStyle.Configuration) -> some View { Button(configuration).buttonStyle(BorderedButtonStyle()) }
}

public nonisolated struct BorderedProminentButtonStyle: PrimitiveButtonStyle {
    public nonisolated init() {}
    public nonisolated func makeBody(configuration: BorderedProminentButtonStyle.Configuration) -> some View { Button(configuration).buttonStyle(BorderedProminentButtonStyle()) }
}

public extension PrimitiveButtonStyle where Self == DefaultButtonStyle {
    nonisolated static var automatic: DefaultButtonStyle { DefaultButtonStyle() }
}

public extension PrimitiveButtonStyle where Self == PlainButtonStyle {
    @MainActor @preconcurrency static var plain: PlainButtonStyle { PlainButtonStyle() }
}

public extension PrimitiveButtonStyle where Self == BorderlessButtonStyle {
    nonisolated static var borderless: BorderlessButtonStyle { BorderlessButtonStyle() }
}

public extension PrimitiveButtonStyle where Self == BorderedButtonStyle {
    nonisolated static var bordered: BorderedButtonStyle { BorderedButtonStyle() }
}

public extension PrimitiveButtonStyle where Self == BorderedProminentButtonStyle {
    nonisolated static var borderedProminent: BorderedProminentButtonStyle { BorderedProminentButtonStyle() }
}

public extension Button {
    @preconcurrency nonisolated init(role: ButtonRole?, action: @escaping @MainActor () -> Void, @ViewBuilder label: () -> Label) {
        self.init(action: action, label: label)
        self.role = role
    }
}

public extension Button where Label == Text {
    @preconcurrency nonisolated init(_ titleKey: LocalizedStringKey, action: @escaping @MainActor () -> Void) {
        self.init(action: action) { Text(titleKey) }
    }
    @_disfavoredOverload @preconcurrency nonisolated init<S>(_ title: S, action: @escaping @MainActor () -> Void) where S : StringProtocol {
        let text = Text(title)
        self.init(action: action) { text }
    }
    @preconcurrency nonisolated init(_ titleKey: LocalizedStringKey, role: ButtonRole?, action: @escaping @MainActor () -> Void) {
        self.init(role: role, action: action) { Text(titleKey) }
    }
    @_disfavoredOverload @preconcurrency nonisolated init<S>(_ title: S, role: ButtonRole?, action: @escaping @MainActor () -> Void) where S : StringProtocol {
        let text = Text(title)
        self.init(role: role, action: action) { text }
    }
}

public extension Button where Label == Text {
    @_disfavoredOverload @preconcurrency nonisolated init(_ titleResource: LocalizedStringResource, action: @escaping @MainActor () -> Void) {
        let text = Text(resource: titleResource)
        self.init(action: action) { text }
    }
    @_disfavoredOverload @preconcurrency nonisolated init(_ titleResource: LocalizedStringResource, role: ButtonRole?, action: @escaping @MainActor () -> Void) {
        let text = Text(resource: titleResource)
        self.init(role: role, action: action) { text }
    }
}

public extension Button where Label == SwiftUI.Label<Text, Image> {
    @preconcurrency nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, action: @escaping @MainActor () -> Void) {
        let label = SwiftUI.Label(titleKey, systemImage: systemImage)
        self.init(action: action) { label }
    }
    @preconcurrency nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, role: ButtonRole?, action: @escaping @MainActor () -> Void) {
        let label = SwiftUI.Label(titleKey, systemImage: systemImage)
        self.init(role: role, action: action) { label }
    }
    @_disfavoredOverload @preconcurrency nonisolated init<S>(_ title: S, systemImage: String, action: @escaping @MainActor () -> Void) where S : StringProtocol {
        let label = SwiftUI.Label(title, systemImage: systemImage)
        self.init(action: action) { label }
    }
    @_disfavoredOverload @preconcurrency nonisolated init<S>(_ title: S, systemImage: String, role: ButtonRole?, action: @escaping @MainActor () -> Void) where S : StringProtocol {
        let label = SwiftUI.Label(title, systemImage: systemImage)
        self.init(role: role, action: action) { label }
    }
    @_disfavoredOverload @preconcurrency nonisolated init(_ titleResource: LocalizedStringResource, systemImage: String, action: @escaping @MainActor () -> Void) {
        let label = SwiftUI.Label(titleResource, systemImage: systemImage)
        self.init(action: action) { label }
    }
    @_disfavoredOverload @preconcurrency nonisolated init(_ titleResource: LocalizedStringResource, systemImage: String, role: ButtonRole?, action: @escaping @MainActor () -> Void) {
        let label = SwiftUI.Label(titleResource, systemImage: systemImage)
        self.init(role: role, action: action) { label }
    }
}

public extension Button where Label == PrimitiveButtonStyleConfiguration.Label {
    nonisolated init(_ configuration: PrimitiveButtonStyleConfiguration) {
        self.init(role: configuration.role, action: { configuration.trigger() }) { configuration.label }
    }
}

public extension View {
    nonisolated func buttonStyle<S>(_ style: S) -> some View where S : ButtonStyle {
        transformEnvironment(\.buttonStyles) { $0.styles.append(.interactive(style)) }
    }
    nonisolated func buttonStyle<S>(_ style: S) -> some View where S : PrimitiveButtonStyle {
        // A built-in style is not run as a body, so it replaces whatever style stands around it.
        transformEnvironment(\.buttonStyles) { $0.styles.append(.primitive(style)) }
    }
    nonisolated func buttonBorderShape(_ shape: ButtonBorderShape) -> some View { environment(\.buttonBorderShape, shape) }
    nonisolated func controlSize(_ controlSize: ControlSize) -> some View { environment(\.controlSize, controlSize) }
}

// MARK: - Layout

private enum BuiltinButtonLook {
    case borderless, plain, bordered, prominent

    init?(_ style: any PrimitiveButtonStyle) {
        switch style {
        case is DefaultButtonStyle, is BorderlessButtonStyle: self = .borderless
        case is PlainButtonStyle: self = .plain
        case is BorderedButtonStyle: self = .bordered
        case is BorderedProminentButtonStyle: self = .prominent
        default: return nil
        }
    }

    var hasPlatter: Bool { self == .bordered || self == .prominent }

    /// The label's font where none is set (`default_font_*`). Without a platter, list rows and bars
    /// keep theirs.
    func font(_ size: ControlSize, inListOrBar: Bool) -> Font? {
        guard size <= .small, self != .plain, hasPlatter || !inListOrBar else { return nil }
        return .subheadline
    }

    /// A disabled plain button fades its whole label, explicit colors too (`list_row_title_colors`).
    @MainActor func opacity(isEnabled: Bool, isPressed: Bool) -> Double {
        (self == .plain && !isEnabled ? 0.5 : 1) * (isPressed ? pressedOpacity : 1)
    }

    /// A disabled bordered button fades its label alone, a foreground style of its own too, over a
    /// platter it leaves as it is (`disabled_under_foreground_style`, `*_content_disabled`).
    func labelOpacity(isEnabled: Bool) -> Double { hasPlatter && !isEnabled ? 0.75 : 1 }

    /// The colors of SwiftUI/Buttons `title_colors_*`, `builtin_plain_*`, `*_content_*` and
    /// `list_row_title_colors`; under a tint a destructive role keeps the tint in a bordered style
    /// (`bordered_tinted`). In a navigation bar an untinted borderless button's shapes are a light
    /// gray, recorded in the light scheme only (`bordered_content_colors`).
    @MainActor func content(role: ButtonRole?, environment: EnvironmentValues, inList: Bool) -> UIColor? {
        let accent = environment.tint?.uiColor ?? .systemBlue
        let label = environment.resolved(.label)
        if !environment.isEnabled {
            switch self {
            case .borderless: return inList ? label.withAlphaComponent(0.25) : environment.resolved(.tertiaryLabel)
            case .plain: return label
            case .bordered, .prominent: return environment.resolved(.tertiaryLabel)
            }
        }
        switch self {
        case .plain: return label
        case .prominent: return .white
        case .borderless: return environment.resolved(role == .destructive ? .systemRed : accent)
        case .bordered: return environment.resolved(role == .destructive && environment.tint == nil ? .systemRed : accent)
        }
    }

    /// The fill behind the label of a bordered button (`*_platter_*`, `bordered_tinted`); nil for
    /// none. In a navigation bar a prominent button ignores its role, and a bordered one without a
    /// tint has no fill (`prominent_content_colors`, `bordered_content_colors`).
    @MainActor func platter(role: ButtonRole?, environment: EnvironmentValues) -> UIColor? {
        guard environment.isEnabled else { return environment.resolved(.secondarySystemFill) }
        let tint = environment.tint?.uiColor
        let inBar = environment[BarItemKey.self]
        if self == .prominent {
            return environment.resolved(tint ?? (role == .destructive && !inBar ? .systemRed : .systemBlue))
        }
        guard let tint else { return inBar ? nil : environment.resolved(.secondarySystemFill) }
        return environment.resolved(tint).withAlphaComponent(environment.colorScheme == .dark ? 0.25 : 0.18)
    }
}

extension ButtonBorderShape {
    /// The outline in a button of `size` (`shape_*`).
    fileprivate func path(in size: CGSize, controlSize: ControlSize) -> Path {
        var bounds = CGRect(origin: .zero, size: size)
        let half = min(size.width, size.height) / 2
        var style = RoundedCornerStyle.continuous
        let radius: CGFloat
        switch kind {
        case .automatic, .capsule:
            radius = half
        case .circle:
            bounds = bounds.insetBy(dx: size.width / 2 - half, dy: size.height / 2 - half)
            (radius, style) = (half, .circular)
        case .roundedRectangle:
            radius = switch controlSize {
            case .mini, .small: 7
            case .regular: 8
            case .large, .extraLarge: 11
            }
        case .radius(let given):
            guard !given.isNaN else { nashiUnimplemented("ButtonBorderShape.roundedRectangle(radius:)") }
            radius = min(max(0, given), half)
        }
        return Path { $0.addRoundedRect(in: bounds, cornerSize: CGSize(width: radius, height: radius), style: style) }
    }
}

/// The space between a label and the edge of its platter (`control_size_*`, `bordered_*_frames`).
/// Below `large`, accessibility text sizes widen it (`default_font_accessibility_category`).
private func platterInsets(_ size: ControlSize, _ category: ContentSizeCategory) -> (horizontal: CGFloat, vertical: CGFloat) {
    let wider: CGFloat = switch category {
    case .accessibilityMedium, .accessibilityLarge, .accessibilityExtraLarge, .accessibilityExtraExtraLarge,
         .accessibilityExtraExtraExtraLarge: 4
    case .extraSmall, .small, .medium, .large, .extraLarge, .extraExtraLarge, .extraExtraExtraLarge: 0
    }
    return switch size {
    case .mini, .small: (10 + wider, 5)
    case .regular: (12 + wider, 7)
    case .large, .extraLarge: (20, 15)
    }
}

/// A label that a circle shows the icon of, without the title, at the icon's own size
/// (`image_shape_*`, `image_label_circle_*`).
@MainActor private protocol IconLabel { var iconView: any View { get } }
extension SwiftUI.Label: IconLabel { var iconView: any View { icon } }

/// How much of a built-in button's look remains while a finger is on it: a choice of the target.
private let pressedOpacity = 0.5

/// The label of a button under a built-in style, with its platter and its pressed state.
internal nonisolated struct ButtonFace<Content: View>: View, LayoutView {
    let content: Content
    fileprivate let look: BuiltinButtonLook
    let role: ButtonRole?
    let isPressed: Bool
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        var inner = environment
        var color = look.content(role: role, environment: environment, inList: engine.isBuildingList)
        var text = color
        let inBar = look == .borderless && environment[BarItemKey.self]
        let isGray = inBar && environment.isEnabled && environment.tint == nil
        if isGray {
            color = environment.colorScheme == .dark ? nil : UIColor(red: 202.0 / 255, green: 202.0 / 255, blue: 202.0 / 255, alpha: 1)
            text = nil
        } else if inBar && environment.isEnabled {
            color = environment.tintColor
            text = color
        } else if inBar {
            text = environment.disabledBarTitle
        }
        inner.buttonContent = ButtonContent(
            drawn: color, text: text,
            unrecordedTitle: isGray && role == .destructive ? "ButtonRole.destructive" : nil,
            keepsBarColors: inBar,
            font: look.font(environment.controlSize, inListOrBar: engine.isBuildingList || environment[BarItemKey.self]))
        let iconOnly = look.hasPlatter && environment.buttonBorderShape == .circle
        let shown: any View = (iconOnly ? (content as? any IconLabel)?.iconView : nil) ?? content
        var child = engine.build(shown, node: node.child(0), environment: inner, revision: revision)
        let opacity = look.opacity(isEnabled: environment.isEnabled, isPressed: isPressed)
        guard look.hasPlatter else {
            if opacity != 1 { child = child.faded(opacity, by: engine) }
            return child
        }
        if let members = child.members {
            child = stackLayout(members, axis: true, spacing: nil, alignment: .center, environment: inner)
        }
        let label = child
        let (horizontal, vertical) = platterInsets(environment.controlSize, environment.sizeCategory)
        let platter = look.platter(role: role, environment: environment)
        func inset(_ rect: CGRect) -> CGRect {
            CGRect(x: rect.minX + horizontal, y: rect.minY + vertical,
                   width: max(0, rect.width - 2 * horizontal), height: max(0, rect.height - 2 * vertical))
        }
        // An unspecified dimension, a NaN, stays unspecified.
        func offered(_ offer: CGSize) -> CGSize {
            CGSize(width: offer.width.isNaN ? .nan : max(0, offer.width - 2 * horizontal),
                   height: offer.height.isNaN ? .nan : max(0, offer.height - 2 * vertical))
        }
        return ViewLayout(isImage: label.isImage, count: 1, sizing: { offer in
            let size = label.size(offered(offer))
            return CGSize(width: size.width + 2 * horizontal, height: size.height + 2 * vertical)
        }, draw: { rect, proposal in
            engine.withOpacity(opacity) {
                let path = environment.buttonBorderShape.path(in: rect.size, controlSize: environment.controlSize)
                if let platter, !rect.isEmpty, !HiddenLayout.active {
                    engine.drawShape(path, paint: ShapePaint(operation: .fill(FillStyle()), color: platter), at: rect.origin)
                }
                return engine.withOpacity(look.labelOpacity(isEnabled: environment.isEnabled)) {
                    label.render(in: inset(rect), proposal: offered(proposal))
                }
            }
        }).withBaselines(of: label) { inset(CGRect(origin: .zero, size: $0)) }
    }
}

extension ViewLayout {
    /// This layout drawn at `opacity`, as are the views of a label that has several.
    @MainActor fileprivate func faded(_ opacity: Double, by engine: ViewEngine) -> ViewLayout {
        var result = self
        result.members = members?.map { $0.faded(opacity, by: engine) }
        result.draw = { rect, proposal in engine.withOpacity(opacity) { draw(rect, proposal) } }
        return result
    }
}

/// `configuration.label`: several views of a button's label stand in a row.
@MainActor private func configurationLabel(_ content: any View, engine: ViewEngine, node: ViewNode,
                                           environment: EnvironmentValues, revision: Int) -> ViewLayout {
    var child = engine.build(content, node: node.child(0), environment: environment, revision: revision)
    if let members = child.members {
        child = stackLayout(members, axis: true, spacing: nil, alignment: .center, environment: environment)
    }
    return child
}

extension ButtonStyleConfiguration.Label: LayoutView {
    func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        configurationLabel(content, engine: engine, node: node, environment: environment, revision: revision)
    }
}

extension PrimitiveButtonStyleConfiguration.Label: LayoutView {
    func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        configurationLabel(content, engine: engine, node: node, environment: environment, revision: revision)
    }
}

/// A style as its body's node holds it: its dynamic properties are installed there as a view's are.
private nonisolated struct MountedStyle<Style>: DynamicProperty, MountProperty {
    var style: Style

    func sameInput(as other: Any) -> Bool {
        (other as? MountedStyle<Style>).map { equal(style, $0.style, structural: true) } ?? false
    }
    @MainActor mutating func mount(on node: ViewNode, slot: [Int], environment: EnvironmentValues, inputChanged: Bool) {
        let engine = node.engine!
        style = engine.updated(engine.prepare(style, node: node, environment: environment, inputChanged: inputChanged, path: slot))
    }
}

// The label is held by its own type, so that equal inputs are seen to be equal.
private nonisolated struct ButtonStyleBody<Style: ButtonStyle, Content: View>: View {
    var mounted: MountedStyle<Style>
    let label: Content
    let isPressed: Bool
    let role: ButtonRole?
    @MainActor var body: some View {
        mounted.style.makeBody(configuration: ButtonStyleConfiguration(label: .init(content: label), isPressed: isPressed, role: role))
    }
}

private nonisolated struct PrimitiveButtonStyleBody<Style: PrimitiveButtonStyle>: View {
    var mounted: MountedStyle<Style>
    let configuration: PrimitiveButtonStyleConfiguration
    @MainActor var body: some View { mounted.style.makeBody(configuration: configuration) }
}

/// The revision under which to build a style's body on `node`: its last one while the style, the
/// configuration and the environment stay equal, so that `makeBody` is not run again
/// (`body_counts_on_state`).
@MainActor private func styleRevision(_ input: Any, node: ViewNode, engine: ViewEngine, environment: EnvironmentValues) -> Int {
    let same = node.previous.map { equal($0, input, structural: true) } == true
        && node.environmentInput?.sameAssignments(as: environment, structural: true) == true
    node.environmentInput = environment
    if same { return node.inputRevision }
    node.dirty = true
    return engine.nextRevision()
}

/// Whether a finger is on a button, kept on the button's node from one pass to the next. A view
/// around the label would hide the label from a bar, which re-evaluates the first view it finds.
@MainActor private final class ButtonPress {
    var isPressed = false
}

/// The body of `Button`.
internal nonisolated struct ButtonLayout<Label: View>: View, LayoutView {
    let label: Label
    let role: ButtonRole?
    let action: @MainActor () -> Void
    // A bar gives a navigation link the shape of a view, not a button's.
    var isLink = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let state = node.updateValue as? ButtonPress ?? ButtonPress()
        node.updateValue = state
        let isPressed = state.isPressed
        let press = { [weak engine] (pressed: Bool) in
            guard state.isPressed != pressed else { return }
            state.isPressed = pressed
            engine?.changePending = true
            engine?.invalidate()
        }
        var outer = environment
        let style = outer.buttonStyles.styles.popLast()
        func builtin(_ look: BuiltinButtonLook) -> ViewLayout {
            TapLayoutView(content: ButtonFace(content: label, look: look, role: role, isPressed: isPressed),
                          count: 1, action: .button(action), isButton: true, marksBarButton: !isLink, press: press)
                .layout(engine: engine, node: node, environment: environment, revision: revision)
        }
        outer.buttonContent = nil
        switch style {
        case nil:
            return builtin(.borderless)
        case .primitive(let style):
            if let look = BuiltinButtonLook(style) { return builtin(look) }
            let configuration = PrimitiveButtonStyleConfiguration(label: .init(content: label), role: role, action: action)
            func build<S: PrimitiveButtonStyle>(_ style: S) -> ViewLayout {
                // A `makeBody` whose type is the label's own is not run (SwiftUI/Buttons `primitive_reads_role`).
                if S.Body.self == PrimitiveButtonStyleConfiguration.Label.self {
                    return engine.build(configuration.label, node: node.child(0), environment: outer, revision: revision)
                }
                let body = PrimitiveButtonStyleBody(mounted: MountedStyle(style: style), configuration: configuration)
                let bodyNode = node.child(0)
                return engine.build(body, node: bodyNode, environment: outer,
                                    revision: styleRevision(body, node: bodyNode, engine: engine, environment: outer))
            }
            return build(style)
        case .interactive(let style):
            let plain = ButtonStyleConfiguration.Label(content: label)
            func wrap<V: View>(_ content: V, revision: Int) -> ViewLayout {
                TapLayoutView(content: content, count: 1, action: .button(action), isButton: true, press: press)
                    .layout(engine: engine, node: node, environment: outer, revision: revision)
            }
            func build<S: ButtonStyle>(_ style: S) -> ViewLayout {
                // As for a primitive style, above (`custom_reads_role`, `pressed_at_rest`).
                if S.Body.self == ButtonStyleConfiguration.Label.self { return wrap(plain, revision: revision) }
                let body = ButtonStyleBody(mounted: MountedStyle(style: style), label: label, isPressed: isPressed, role: role)
                return wrap(body, revision: styleRevision(body, node: node.child(0), engine: engine, environment: outer))
            }
            return build(style)
        }
    }
}
