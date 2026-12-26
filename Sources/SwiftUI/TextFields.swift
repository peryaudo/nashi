// SPDX-License-Identifier: Apache-2.0

// Declaration inventory: docs/spec/SwiftUI/TextFields.md.

import Foundation
import UIKit
internal import NashiFontBackend
internal import NashiRuntime

public nonisolated struct TextField<Label>: View where Label : View {
    internal let text: Binding<String>
    internal let prompt: Text?
    internal let axis: Axis?
    internal let label: Label
    public var body: Never { nashiUnimplemented("TextField.body") }
}

extension TextField {
    public nonisolated init(text: Binding<String>, prompt: Text? = nil, @ViewBuilder label: () -> Label) {
        self.text = text
        self.prompt = prompt
        self.axis = nil
        self.label = label()
    }
    public nonisolated init(text: Binding<String>, prompt: Text? = nil, axis: Axis, @ViewBuilder label: () -> Label) {
        self.text = text
        self.prompt = prompt
        self.axis = axis
        self.label = label()
    }
}

extension TextField where Label == Text {
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>) {
        self.init(text: text, prompt: nil) { Text(titleKey) }
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>) where S : StringProtocol {
        self.init(text: text, prompt: nil) { Text(title) }
    }
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>, prompt: Text?) {
        self.init(text: text, prompt: prompt) { Text(titleKey) }
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>, prompt: Text?) where S : StringProtocol {
        self.init(text: text, prompt: prompt) { Text(title) }
    }
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>, axis: Axis) {
        self.init(text: text, prompt: nil, axis: axis) { Text(titleKey) }
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>, axis: Axis) where S : StringProtocol {
        self.init(text: text, prompt: nil, axis: axis) { Text(title) }
    }
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>, prompt: Text?, axis: Axis) {
        self.init(text: text, prompt: prompt, axis: axis) { Text(titleKey) }
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>, prompt: Text?, axis: Axis) where S : StringProtocol {
        self.init(text: text, prompt: prompt, axis: axis) { Text(title) }
    }
}

public nonisolated struct SecureField<Label>: View where Label : View {
    internal let text: Binding<String>
    internal let prompt: Text?
    internal let label: Label
    public var body: Never { nashiUnimplemented("SecureField.body") }
}

extension SecureField {
    public nonisolated init(text: Binding<String>, prompt: Text? = nil, @ViewBuilder label: () -> Label) {
        self.text = text
        self.prompt = prompt
        self.label = label()
    }
}

extension SecureField where Label == Text {
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>) {
        self.init(text: text, prompt: nil) { Text(titleKey) }
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>) where S : StringProtocol {
        self.init(text: text, prompt: nil) { Text(title) }
    }
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>, prompt: Text?) {
        self.init(text: text, prompt: prompt) { Text(titleKey) }
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>, prompt: Text?) where S : StringProtocol {
        self.init(text: text, prompt: prompt) { Text(title) }
    }
}

public protocol TextFieldStyle {}

public struct DefaultTextFieldStyle: TextFieldStyle {
    public init() {}
}

public struct PlainTextFieldStyle: TextFieldStyle {
    public init() {}
}

public struct RoundedBorderTextFieldStyle: TextFieldStyle {
    public init() {}
}

extension TextFieldStyle where Self == DefaultTextFieldStyle {
    public static var automatic: DefaultTextFieldStyle { DefaultTextFieldStyle() }
}

extension TextFieldStyle where Self == PlainTextFieldStyle {
    public static var plain: PlainTextFieldStyle { PlainTextFieldStyle() }
}

extension TextFieldStyle where Self == RoundedBorderTextFieldStyle {
    public static var roundedBorder: RoundedBorderTextFieldStyle { RoundedBorderTextFieldStyle() }
}

public struct SubmitLabel: Sendable {
    fileprivate let returnKey: UIReturnKeyType
    public static var `continue`: SubmitLabel { SubmitLabel(returnKey: .`continue`) }
    public static var done: SubmitLabel { SubmitLabel(returnKey: .done) }
    public static var go: SubmitLabel { SubmitLabel(returnKey: .go) }
    public static var join: SubmitLabel { SubmitLabel(returnKey: .join) }
    public static var next: SubmitLabel { SubmitLabel(returnKey: .next) }
    public static var `return`: SubmitLabel { SubmitLabel(returnKey: .`default`) }
    public static var route: SubmitLabel { SubmitLabel(returnKey: .route) }
    public static var search: SubmitLabel { SubmitLabel(returnKey: .search) }
    public static var send: SubmitLabel { SubmitLabel(returnKey: .send) }
}

public struct SubmitTriggers: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }

    public static let text = SubmitTriggers(rawValue: 1 << 0)
    public static let search = SubmitTriggers(rawValue: 1 << 2)
}

public struct TextInputAutocapitalization: Sendable {
    fileprivate let type: UITextAutocapitalizationType
    public static var never: TextInputAutocapitalization { TextInputAutocapitalization(type: .none) }
    public static var words: TextInputAutocapitalization { TextInputAutocapitalization(type: .words) }
    public static var sentences: TextInputAutocapitalization { TextInputAutocapitalization(type: .sentences) }
    public static var characters: TextInputAutocapitalization { TextInputAutocapitalization(type: .allCharacters) }

    private init(type: UITextAutocapitalizationType) { self.type = type }
    public init?(_ type: UITextAutocapitalizationType) { self.type = type }
}

@frozen @propertyWrapper public struct FocusState<Value>: DynamicProperty where Value : Hashable {
    @frozen @propertyWrapper public struct Binding {
        @usableFromInline internal let box: FocusBox<Value>
        internal init(box: FocusBox<Value>) { self.box = box }
        public var wrappedValue: Value {
            get { box.storage.read() }
            nonmutating set { box.request(newValue) }
        }
        public var projectedValue: FocusState<Value>.Binding { self }
    }

    @usableFromInline internal var box: FocusBox<Value>

    public var wrappedValue: Value {
        get { box.storage.read() }
        nonmutating set { box.request(newValue) }
    }
    public var projectedValue: FocusState<Value>.Binding { Binding(box: box) }

    public init() where Value == Bool { box = FocusBox(false) }
    public init<T>() where Value == T?, T : Hashable { box = FocusBox(nil) }
}

extension FocusState: MountProperty {
    internal func sameInput(as other: Any) -> Bool {
        (other as? FocusState<Value>)?.box === box
    }
    @MainActor internal mutating func mount(on node: ViewNode, slot: [Int], environment: EnvironmentValues, inputChanged: Bool) {
        if let existing = node.states[slot] as? FocusBox<Value> {
            box = existing
        } else {
            let mounted = FocusBox(box.storage.initial)
            mounted.storage.attach(to: node)
            mounted.engine = node.engine
            node.states[slot] = mounted
            box = mounted
        }
    }
}

public extension View {
    nonisolated func textFieldStyle<S>(_ style: S) -> some View where S : TextFieldStyle {
        let border: UITextField.BorderStyle? = switch style {
        case is DefaultTextFieldStyle, is PlainTextFieldStyle: UITextField.BorderStyle.none
        case is RoundedBorderTextFieldStyle: .roundedRect
        default: nil
        }
        guard let border else { nashiUnimplemented("View.textFieldStyle(_:)") }
        return environment(\.textFieldBorder, border)
    }
    nonisolated func submitLabel(_ submitLabel: SubmitLabel) -> some View {
        environment(\.textFieldReturnKey, submitLabel.returnKey)
    }
    nonisolated func onSubmit(of triggers: SubmitTriggers = .text, _ action: @escaping () -> Void) -> some View {
        transformEnvironment(\.submitActions) { $0.append(SubmitAction(triggers: triggers, run: action)) }
    }
    nonisolated func keyboardType(_ type: UIKeyboardType) -> some View {
        environment(\.textFieldKeyboard, type)
    }
    nonisolated func textInputAutocapitalization(_ autocapitalization: TextInputAutocapitalization?) -> some View {
        transformEnvironment(\.textFieldCapitalization) { if let autocapitalization { $0 = autocapitalization.type } }
    }
    nonisolated func focused(_ condition: FocusState<Bool>.Binding) -> some View {
        FocusedView(content: self, box: condition.box, value: true)
    }
    nonisolated func focused<Value>(_ binding: FocusState<Value>.Binding, equals value: Value) -> some View where Value : Hashable {
        FocusedView(content: self, box: binding.box, value: value)
    }
}

// MARK: - Environment

internal struct SubmitAction {
    let triggers: SubmitTriggers
    let run: () -> Void
}

private enum TextFieldBorderKey: EnvironmentKey {
    static var defaultValue: UITextField.BorderStyle { UITextField.BorderStyle.none }
}
private enum TextFieldReturnKeyKey: EnvironmentKey {
    static var defaultValue: UIReturnKeyType { .default }
}
private enum TextFieldKeyboardKey: EnvironmentKey {
    static var defaultValue: UIKeyboardType { .default }
}
private enum TextFieldCapitalizationKey: EnvironmentKey {
    static var defaultValue: UITextAutocapitalizationType { .sentences }
}
private enum SubmitActionsKey: EnvironmentKey {
    static var defaultValue: [SubmitAction] { [] }
}

extension EnvironmentValues {
    var textFieldBorder: UITextField.BorderStyle {
        get { self[TextFieldBorderKey.self] }
        set { self[TextFieldBorderKey.self] = newValue }
    }
    var textFieldReturnKey: UIReturnKeyType {
        get { self[TextFieldReturnKeyKey.self] }
        set { self[TextFieldReturnKeyKey.self] = newValue }
    }
    var textFieldKeyboard: UIKeyboardType {
        get { self[TextFieldKeyboardKey.self] }
        set { self[TextFieldKeyboardKey.self] = newValue }
    }
    var textFieldCapitalization: UITextAutocapitalizationType {
        get { self[TextFieldCapitalizationKey.self] }
        set { self[TextFieldCapitalizationKey.self] = newValue }
    }
    var submitActions: [SubmitAction] {
        get { self[SubmitActionsKey.self] }
        set { self[SubmitActionsKey.self] = newValue }
    }
}

extension EnvironmentValues {
    // The search field of `searchable` submits nothing, so an action for it could never run.
    func requireNoSearchSubmit() {
        if submitActions.contains(where: { $0.triggers.contains(.search) }) { nashiUnimplemented("View.onSubmit(of:_:)") }
    }
}

// MARK: - Focus

@MainActor internal protocol FocusFollowing: AnyObject {
    func follow(_ registrations: [TextEntry.Registration], focused: UIView?)
}

// The value of one focus state. It reads what has the focus, so a write only asks for it.
@usableFromInline internal final class FocusBox<Value: Hashable>: @unchecked Sendable {
    let storage: StateStorage<Value>
    weak var engine: ViewEngine?
    init(_ value: Value) { storage = StateStorage(value) }

    func request(_ value: Value) {
        nonisolated(unsafe) let value = value
        RunLoop.main.perform { [weak self] in
            MainActor.assumeIsolated { self?.move(to: value) }
        }
    }

    @MainActor private func move(to value: Value) {
        guard let engine else { return }
        engine.host?.window?.layoutIfNeeded()
        let registrations = engine.textEntry.registrations.filter { $0.box === self }
        if value == storage.initial {
            guard let focused = engine.textEntry.focused,
                  registrations.contains(where: { $0.fields.contains(focused) }) else { return }
            _ = focused.resignFirstResponder()
            return
        }
        // Views that share a value: the last takes the focus, and of the fields one view holds the first.
        guard let target = registrations.last(where: { $0.value == AnyHashable(value) && !$0.fields.isEmpty }),
              !target.fields.contains(where: \.isFirstResponder) else { return }
        _ = target.fields[0].becomeFirstResponder()
    }
}

extension FocusBox: FocusFollowing {
    @MainActor func follow(_ registrations: [TextEntry.Registration], focused: UIView?) {
        let found = registrations.first { registration in
            registration.box === self && focused.map(registration.fields.contains) == true
        }
        storage.write(found?.value.base as? Value ?? storage.initial)
    }
}

// The fields and focus modifiers of one hosting view's picture.
@MainActor internal final class TextEntry {
    struct Registration {
        let box: any FocusFollowing
        let value: AnyHashable
        let fields: [UIView]
    }
    private final class Follower {
        weak var box: (any FocusFollowing)?
        init(_ box: any FocusFollowing) { self.box = box }
    }
    private(set) var drawn: [UIView] = []
    private(set) var registrations: [Registration] = []
    private var previous: [UIView] = []
    private var followers: [ObjectIdentifier: Follower] = [:]
    private var inPass = false

    var focused: UIView? { drawn.first { $0.isFirstResponder } }
    var drawnCount: Int { drawn.count }

    func draw(_ view: UIView) { drawn.append(view) }

    func register(_ box: any FocusFollowing, value: AnyHashable, from start: Int) {
        registrations.append(Registration(box: box, value: value, fields: Array(drawn[start...])))
        followers[ObjectIdentifier(box)] = Follower(box)
    }

    /// The fields and focus modifiers drawn since the counts were taken, as a list row's.
    struct Part {
        fileprivate(set) var fields: [UIView] = []
        fileprivate(set) var registrations: [Registration] = []
    }

    func part(from drawnStart: Int, registrations start: Int) -> Part {
        Part(fields: Array(drawn[drawnStart...]), registrations: Array(registrations[start...]))
    }

    /// Takes a part of an earlier pass into this one, so that its fields stay and keep their focus.
    func keep(_ part: Part) {
        drawn += part.fields
        registrations += part.registrations
        // A value written to a field's accessibility element follows what is typed out of sight.
        for case let field as UITextField in part.fields where field.accessibilityValue != nil {
            field.accessibilityValue = shownValue(field.text ?? "", placeholder: field.placeholder ?? "",
                                                  secure: field.isSecureTextEntry)
        }
    }

    func beginPass() {
        inPass = true
        previous = drawn
        for view in previous { nashiHoldHostedFocus(view, true) }
        drawn = []
        registrations = []
    }

    func endPass() {
        for view in previous {
            nashiHoldHostedFocus(view, false)
            if !drawn.contains(view) {
                _ = view.resignFirstResponder()
                view.superview?.removeFromSuperview()
            }
        }
        previous = []
        inPass = false
        focusChanged()
    }

    func focusChanged() {
        guard !inPass else { return }
        followers = followers.filter { $0.value.box != nil }
        let focused = focused
        for follower in followers.values { follower.box?.follow(registrations, focused: focused) }
    }
}

internal nonisolated struct FocusedView<Content: View, Value: Hashable>: View, LayoutView {
    let content: Content
    let box: FocusBox<Value>
    let value: Value
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let layout = engine.build(content, node: node.child(0), environment: environment, revision: revision)
        func registering(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            let draw = layout.draw
            result.draw = { rect, proposal in
                let start = engine.textEntry.drawnCount
                let preferences = draw(rect, proposal)
                if !HiddenLayout.active { engine.textEntry.register(box, value: AnyHashable(value), from: start) }
                return preferences
            }
            return result
        }
        var result = registering(layout)
        result.members = layout.members.map { $0.map(registering) }
        return result
    }
}

// MARK: - Accessibility

extension AccessibilityElements {
    // No label, the text or placeholder as value, and traits without a public constant: one of a field,
    // one while it is edited and one of hidden text.
    func textField(_ view: UIView, value: String?, secure: Bool, in rect: CGRect) {
        guard collecting else { return }
        view.isAccessibilityElement = true
        // The view is kept from pass to pass, so what a modifier wrote last time is taken back.
        view.accessibilityLabel = nil
        view.accessibilityValue = value
        var traits: UInt64 = 1 << 18
        if view.isFirstResponder { traits |= 1 << 21 }
        if secure { traits |= 1 << 24 }
        view.accessibilityTraits = UIAccessibilityTraits(rawValue: traits)
        modified = true
        add(HostedElement(kind: .field, frame: rect, traits: view.accessibilityTraits, view: view))
    }
}

// MARK: - Fields

// A view of no public class around a field.
@MainActor private final class FieldHolder: UIView {}

// What one field keeps from pass to pass: its view and the value it last took from the binding.
@MainActor private final class FieldMount {
    let view: UIView
    // The recorded field stands at the origin of a view of its own.
    let holder = FieldHolder(frame: .zero)
    var binding: Binding<String>
    var submitActions: [SubmitAction] = []
    var seen: String
    weak var engine: ViewEngine?

    init(view: UIView, binding: Binding<String>) {
        self.view = view
        self.binding = binding
        seen = binding.wrappedValue
        holder.addSubview(view)
        text = seen
    }

    var text: String {
        get { (view as? UITextField)?.text ?? (view as? UITextView)?.text ?? "" }
        set {
            if let field = view as? UITextField { field.text = newValue } else { (view as? UITextView)?.text = newValue }
        }
    }

    // SwiftUI/TextFields/typing_writes_binding: the focus and each edit write the field's text twice.
    func write() {
        let typed = text
        binding.wrappedValue = typed
        binding.wrappedValue = typed
        seen = binding.wrappedValue
    }

    func focusChanged(_ focused: Bool) {
        if focused {
            write()
        } else {
            // What the binding would not take is given up with the focus (binding_rejects_typed).
            seen = binding.wrappedValue
            text = seen
        }
        engine?.textEntry.focusChanged()
        engine?.invalidate()
    }

    // The return key runs the actions and ends the editing (Tests/TextFieldsApp's recording).
    func submit() {
        for action in submitActions.reversed() where action.triggers.contains(.text) { action.run() }
        if view.isFirstResponder { _ = view.resignFirstResponder() }
    }
}

// The first text of a label, which a field without a prompt takes as its placeholder.
@MainActor private func labelText(_ view: any View) -> Text? {
    if let text = view as? Text { return text }
    if let container = view as? any ContainerView { return container.children().lazy.compactMap { labelText($0.view) }.first }
    if let stack = view as? any LabelStack { return labelText(stack.stacked) }
    if view is Color || view is EmptyView { return nil }
    if let modified = view as? any FramedLabel { return labelText(modified.framed) }
    nashiUnimplemented("a text field label of \(type(of: view))")
}

@MainActor private protocol LabelStack { var stacked: any View { get } }
extension HStack: LabelStack { fileprivate var stacked: any View { content } }
extension VStack: LabelStack { fileprivate var stacked: any View { content } }
extension ZStack: LabelStack { fileprivate var stacked: any View { content } }
@MainActor private protocol FramedLabel { var framed: any View { get } }
extension LayoutModifierView: FramedLabel { fileprivate var framed: any View { content } }

private struct FieldContent {
    let text: Binding<String>
    let prompt: Text?
    let label: any View
    let axis: Axis?
    let secure: Bool
}

// What a field reads as: its placeholder while it is empty, and a bullet for each hidden character.
private func shownValue(_ text: String, placeholder: String, secure: Bool) -> String? {
    if text.isEmpty { return placeholder.isEmpty ? nil : placeholder }
    return secure ? String(repeating: "\u{2022}", count: text.count) : text
}

// docs/spec/SwiftUI/TextFields.md, "Target behavior".
@MainActor private func fieldLayout(_ content: FieldContent, engine: ViewEngine, node: ViewNode,
                                    environment: EnvironmentValues) -> ViewLayout {
    let value = EvaluationContext.evaluate(on: node) { content.text.wrappedValue }
    let shownPrompt = content.prompt ?? labelText(content.label)
    let placeholder = shownPrompt?.oneStyleContent(in: environment, api: "TextField prompt") ?? ""
    let font = Text("").resolvedFont(in: environment).font
    let placeholderFont = shownPrompt?.resolvedFont(in: environment).font ?? font
    let vertical = content.axis == .vertical
    let border = environment.textFieldBorder

    let mount: FieldMount
    if let existing = node.updateValue as? FieldMount, (existing.view is UITextView) == vertical {
        mount = existing
    } else {
        mount = FieldMount(view: vertical ? nashiMakeHostedTextView() : UITextField(frame: .zero), binding: content.text)
        node.updateValue = mount
        nashiHostTextInput(mount.view, { [weak mount] in
            mount?.write()
        }, { [weak mount] focused in
            mount?.focusChanged(focused)
        }, { [weak mount] in
            mount?.submit()
        })
    }
    mount.engine = engine
    mount.binding = content.text
    mount.submitActions = environment.submitActions
    if value != mount.seen {
        mount.seen = value
        mount.text = value
    }

    let color = environment.foregroundPaint == nil ? UIColor.label : environment.foregroundColor()
    let alignment: NSTextAlignment = switch environment.multilineTextAlignment {
    case .leading: .natural
    case .center: .center
    case .trailing: environment.layoutDirection == .rightToLeft ? .left : .right
    }
    if let field = mount.view as? UITextField {
        field.placeholder = placeholder.isEmpty ? nil : placeholder
        field.isSecureTextEntry = content.secure
        field.font = font
        field.textColor = color
        field.textAlignment = alignment
        field.borderStyle = border
        field.isEnabled = environment.isEnabled
        field.keyboardType = environment.textFieldKeyboard
        field.returnKeyType = environment.textFieldReturnKey
        field.autocapitalizationType = environment.textFieldCapitalization
        field.tintColor = environment.tint.map { environment.resolved($0.uiColor) }
    } else if let area = mount.view as? UITextView {
        area.tintColor = environment.tint.map { environment.resolved($0.uiColor) }
    }
    nashiSetHostedPlaceholderLook(mount.view, placeholderFont,
                                  shownPrompt?.foreground.map { environment.foregroundColor(own: $0) })

    let scale = UIScreen.main.scale
    func upToPixel(_ length: CGFloat) -> CGFloat { ((length * scale) - 0.001).rounded(.up) / scale }
    typealias Face = (font: UIFont, face: FontFace)
    func measured(_ text: String, _ set: Face, width: CGFloat = .nan) -> (size: CGSize, lines: [(String, CGRect)]) {
        let laid = Text.layout(text, font: set.font, face: set.face, proposal: CGSize(width: width, height: .nan),
                               alignment: environment.multilineTextAlignment, direction: environment.layoutDirection)
        return (laid.size, laid.lines)
    }
    // A field's line is the font's ascender and descender, without the gap `Text` keeps under them.
    func line(_ set: Face) -> CGFloat { set.font.ascender - set.font.descender }
    // A placeholder in the system font takes its line in whole points, one in another face in pixels.
    func promptLine(_ set: Face) -> CGFloat {
        nashiIsSystemFont(set.font) ? line(set).rounded(.up) : upToPixel(line(set))
    }
    // A field that holds text adds 5/3 points to its line.
    func holding(_ set: Face) -> CGFloat { upToPixel(line(set) + 5.0 / 3) }
    let ordinary = Text("").resolvedFont(in: environment)
    let prompted = shownPrompt?.resolvedFont(in: environment) ?? ordinary
    let system = Font.system(size: 17).resolved(environment.sizeCategory)
    let rounded = border == .roundedRect
    // What the rounded style adds to the text's width; a vertical field's view stands that far in
    // (axis_vertical_many_lines).
    let inset: CGFloat = !rounded ? 0 : vertical ? 12 : 14
    // A vertical field's lines: 22 points each in the default font.
    func step(_ set: Face) -> CGFloat { environment.font == nil ? holding(set) : upToPixel(line(set)) }
    // The height of a vertical field's lines in a field `width` wide.
    func lineHeights(_ width: CGFloat) -> CGFloat {
        let shown = mount.text.isEmpty ? placeholder : mount.text
        let set = mount.text.isEmpty ? prompted : ordinary
        let wrap = width.isNaN ? .nan : max(0, width - inset)
        return CGFloat(shown.isEmpty ? 1 : max(1, measured(shown, set, width: wrap).lines.count)) * step(set)
    }
    if let area = mount.view as? UITextView {
        nashiSetHostedTextViewLook(area, placeholder, font, color, alignment, environment.isEnabled,
                                   step(mount.text.isEmpty ? prompted : ordinary), rounded)
    }
    func size(_ offer: CGSize) -> CGSize {
        let typed = mount.text
        let shown = typed.isEmpty ? placeholder : typed
        let shownSet = typed.isEmpty ? prompted : ordinary
        let bounded = !offer.width.isNaN && offer.width != .greatestFiniteMagnitude
        let width = bounded ? max(0, offer.width)
            : (shown.isEmpty ? 0 : measured(shown, shownSet).size.width) + inset
        var height: CGFloat
        if vertical {
            height = lineHeights(bounded ? width : .nan) + (rounded ? 8 : 0)
            if !offer.height.isNaN { height = min(height, max(0, offer.height)) }
        } else {
            // A field that never held text nor the focus is as high as one of the system font.
            let held = !typed.isEmpty || nashiHostedTextWasUsed(mount.view)
            let prompting = typed.isEmpty && !placeholder.isEmpty ? promptLine(prompted) : 0
            if content.secure && !mount.view.isFirstResponder {
                height = max(upToPixel(line(ordinary)), prompting)
            } else {
                height = max(holding(held ? ordinary : system), prompting)
            }
            if rounded {
                // The rounded style adds 8 points to the field's height, and is at least 34 high.
                height = max(34, height + 8)
            }
        }
        return CGSize(width: width, height: height)
    }

    var layout = ViewLayout(count: 1, sizing: size, draw: { rect, _ in
        guard let host = engine.host else { return [:] }
        let taken = size(rect.size)
        let slot = CGRect(x: rect.minX, y: rect.midY - taken.height / 2, width: rect.width, height: taken.height)
        // Layout D2: a view's corners are rounded to the nearest pixel.
        func pixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
        let minX = pixel(slot.minX), minY = pixel(slot.minY)
        let snapped = CGRect(x: minX, y: minY, width: pixel(slot.maxX) - minX, height: pixel(slot.maxY) - minY)
        let destination = engine.drawingView ?? host
        mount.holder.frame = destination.convert(snapped, from: host.window)
        var shownFrame = snapped
        if vertical && rounded {
            let height = max(0, min(lineHeights(slot.width), slot.height - 8))
            let x = pixel(slot.minX + inset / 2), y = pixel(slot.midY - height / 2)
            shownFrame = CGRect(x: x, y: y, width: max(0, snapped.width - inset), height: height)
        }
        mount.view.frame = shownFrame.offsetBy(dx: -snapped.minX, dy: -snapped.minY)
        mount.view.isHidden = HiddenLayout.active
        mount.view.alpha = 1
        destination.addSubview(mount.holder)
        engine.textEntry.draw(mount.view)
        if !HiddenLayout.active {
            let shown = shownValue(mount.text, placeholder: placeholder, secure: content.secure)
            engine.accessibility.textField(mount.view, value: shown, secure: content.secure, in: shownFrame)
        }
        return [:]
    })
    layout.fitsInWholePoints = true
    return layout
}

extension TextField: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        fieldLayout(FieldContent(text: text, prompt: prompt, label: label, axis: axis, secure: false),
                    engine: engine, node: node, environment: environment)
    }
}

extension SecureField: LayoutView {
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        fieldLayout(FieldContent(text: text, prompt: prompt, label: label, axis: nil, secure: true),
                    engine: engine, node: node, environment: environment)
    }
}

@_silgen_name("_NashiIsSystemFont")
@MainActor
internal func nashiIsSystemFont(_ font: UIFont) -> Bool

@_silgen_name("_NashiSystemUnderline")
@MainActor
internal func nashiSystemUnderline(_ font: UIFont) -> (offset: CGFloat, thickness: CGFloat)?

@_silgen_name("_NashiHostTextInput")
@MainActor
private func nashiHostTextInput(_ view: UIView, _ edited: @escaping () -> Void,
                                _ focusChanged: @escaping (Bool) -> Void, _ submit: @escaping () -> Void)

@_silgen_name("_NashiHoldHostedFocus")
@MainActor
private func nashiHoldHostedFocus(_ view: UIView, _ hold: Bool)

@_silgen_name("_NashiHostedTextWasUsed")
@MainActor
private func nashiHostedTextWasUsed(_ view: UIView) -> Bool

@_silgen_name("_NashiSetHostedPlaceholderLook")
@MainActor
private func nashiSetHostedPlaceholderLook(_ view: UIView, _ font: UIFont?, _ color: UIColor?)

@_silgen_name("_NashiMakeHostedTextView")
@MainActor
private func nashiMakeHostedTextView() -> UITextView

@_silgen_name("_NashiSetHostedTextViewLook")
@MainActor
private func nashiSetHostedTextViewLook(_ view: UITextView, _ placeholder: String, _ font: UIFont,
                                        _ color: UIColor, _ alignment: NSTextAlignment, _ enabled: Bool,
                                        _ lineStep: CGFloat, _ rounded: Bool)
