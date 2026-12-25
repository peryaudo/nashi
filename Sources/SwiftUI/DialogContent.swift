// SPDX-License-Identifier: Apache-2.0

// What an alert or a confirmation dialog shows, read from its views (docs/spec/SwiftUI/Dialogs.md,
// "Target behavior").
import Foundation
internal import NashiRuntime

internal enum DialogKind {
    case alert, confirmation
}

// What the modifiers around a button, a field or a message say: the environment and `disabled` it
// stands in.
internal struct DialogMarks {
    var environment: EnvironmentValues
    var enabled = true
}

// An `onChange(of:)` of the actions, which runs when a later evaluation has another value.
@MainActor internal protocol DialogObserver {
    var wrappedView: any View { get }
    func change(from previous: any DialogObserver) -> (() -> Void)?
}

internal struct DialogAction {
    var title: String
    var role: ButtonRole?
    var enabled: Bool
    var run: @MainActor () -> Void
}

internal struct DialogField {
    var placeholder: String
    var text: Binding<String>
    var secure: Bool
    var marks: DialogMarks
}

internal struct DialogContent {
    var title: String?
    var message: String?
    var actions: [DialogAction] = []
    var fields: [DialogField] = []
    var observers: [any DialogObserver] = []
}

// The views as the builder of a dialog gave them.
internal struct DialogSource {
    let kind: DialogKind
    let title: Text
    let visibility: Visibility
    let actions: (any View)?
    let message: (any View)?

    @MainActor func content(in environment: EnvironmentValues) -> DialogContent {
        var result = DialogContent()
        if kind == .alert || visibility == .visible {
            let title = title.resolvedContent(in: environment)
            if !title.isEmpty { result.title = title }
        }
        // Only what is written on the views of the dialog submits its fields.
        var inherited = environment
        inherited.submitActions = []
        let marks = DialogMarks(environment: inherited)
        if let message, let (text, marks) = firstText(message, marks) {
            let shown = text.resolvedContent(in: marks.environment)
            if !shown.isEmpty { result.message = shown }
        }
        if let actions { read(actions, marks, into: &result) }
        switch kind {
        case .alert: result.actions = alertActions(result.actions)
        case .confirmation:
            // The empty list gets "OK"; a list of cancel buttons alone leaves nothing (the dialog is
            // closed by a tap outside). Disabled buttons are left out.
            if result.actions.isEmpty { result.actions = [plainAction("OK")] }
            result.actions = result.actions.filter { $0.role != .cancel && $0.enabled }
            result.fields = []
        }
        return result
    }

    private func alertActions(_ actions: [DialogAction]) -> [DialogAction] {
        var actions = actions
        if let last = actions.lastIndex(where: { $0.role == .cancel }) {
            actions = actions.enumerated().filter { $0.element.role != .cancel || $0.offset == last }.map(\.element)
        } else if actions.contains(where: { $0.role == .destructive }) {
            actions.append(plainAction("Cancel", role: .cancel))
        }
        return actions.isEmpty ? [plainAction("OK")] : actions
    }

    private func plainAction(_ title: String, role: ButtonRole? = nil) -> DialogAction {
        DialogAction(title: title, role: role, enabled: true, run: {})
    }

    // What one modifier view says about its content, and the content; nil for any other view.
    @MainActor private func unwrapped(_ view: any View, _ marks: DialogMarks) -> (any View, DialogMarks)? {
        var marks = marks
        if let effect = view as? any DialogDisabling {
            marks.enabled = marks.enabled && !effect.disablesContent
            return (effect.wrappedView, marks)
        }
        if let setting = view as? any DialogEnvironment {
            setting.set(&marks.environment)
            return (setting.wrappedView, marks)
        }
        if let modified = view as? any DialogModified {
            guard let attached = modified.dialogModifier as? AccessibilityAttachmentModifier else {
                nashiUnimplemented("View.modifier(_:) in a dialog")
            }
            // iOS states no label or value written on a part, and no view here holds an identifier or
            // a hint.
            for write in attached.writes {
                switch write {
                case .identifier, .hint, .hintResource, .label, .labelResource, .value, .valueResource: break
                case .addTraits, .removeTraits, .hidden, .element:
                    nashiUnimplemented("\(write.changingMember ?? "an accessibility modifier") in a dialog")
                }
            }
            return (modified.wrappedView, marks)
        }
        if let wrapper = view as? any DialogWrapper { return (wrapper.wrappedView, marks) }
        if view is any DialogObserver { nashiUnimplemented("View.onChange(of:_:) in a dialog label") }
        return nil
    }

    @MainActor private func read(_ view: any View, _ marks: DialogMarks, into result: inout DialogContent) {
        func add(_ label: any View, role: ButtonRole? = nil, run: @escaping @MainActor () -> Void = {}) {
            guard let (title, inner) = firstText(label, marks) else { return }
            result.actions.append(DialogAction(title: title.resolvedContent(in: inner.environment), role: role,
                                               enabled: marks.enabled, run: run))
        }
        if let button = view as? any DialogButton {
            add(button.dialogLabel, role: button.dialogRole, run: button.dialogAction)
        } else if let field = view as? any DialogInput {
            result.fields.append(field.dialogField(marks))
        } else if let toggle = view as? any DialogToggle {
            // An alert shows the label of a toggle and a loose text as buttons; a dialog leaves them out.
            if kind == .alert { add(toggle.dialogLabel) }
        } else if let text = view as? Text {
            if kind == .alert { add(text) }
        } else if let container = view as? any ContainerView {
            for child in container.children() { read(child.view, marks, into: &result) }
        } else if let observer = view as? any DialogObserver {
            result.observers.append(observer)
            read(observer.wrappedView, marks, into: &result)
        } else if let (content, inner) = unwrapped(view, marks) {
            read(content, inner, into: &result)
        } else if let body = bodyOrNothing(view, of: "action") {
            read(body, marks, into: &result)
        }
    }

    // The first text of a label or a message, with what is written on the way to it.
    @MainActor private func firstText(_ view: any View, _ marks: DialogMarks) -> (Text, DialogMarks)? {
        if let text = view as? Text { return (text, marks) }
        if let label = view as? any DialogTitled { return firstText(label.titleView, marks) }
        if let container = view as? any ContainerView {
            return container.children().lazy.compactMap { firstText($0.view, marks) }.first
        }
        if let (content, inner) = unwrapped(view, marks) { return firstText(content, inner) }
        return bodyOrNothing(view, of: "label").flatMap { firstText($0, marks) }
    }

    // A view of the app's own is read through its body. Pictures and spacing are left out.
    @MainActor private func bodyOrNothing(_ view: any View, of part: String) -> (any View)? {
        if view is Image || view is Color || view is EmptyView || view is Spacer || view is Divider { return nil }
        return dialogBody(view, of: part)
    }
}

@MainActor private func dialogBody<V: View>(_ view: V, of part: String) -> any View {
    if V.Body.self == Never.self { nashiUnimplemented("a dialog \(part) of \(V.self)") }
    return view.body
}

@MainActor private protocol DialogButton {
    var dialogLabel: any View { get }
    var dialogRole: ButtonRole? { get }
    var dialogAction: @MainActor () -> Void { get }
}
extension Button: DialogButton {
    fileprivate var dialogLabel: any View { label }
    fileprivate var dialogRole: ButtonRole? { role }
    fileprivate var dialogAction: @MainActor () -> Void { action }
}

@MainActor private protocol DialogToggle { var dialogLabel: any View { get } }
extension Toggle: DialogToggle { fileprivate var dialogLabel: any View { label } }

@MainActor private protocol DialogInput { func dialogField(_ marks: DialogMarks) -> DialogField }
extension TextField: DialogInput {
    fileprivate func dialogField(_ marks: DialogMarks) -> DialogField {
        let shown = prompt ?? label as? Text
        return DialogField(placeholder: shown?.resolvedContent(in: marks.environment) ?? "", text: text,
                           secure: false, marks: marks)
    }
}
extension SecureField: DialogInput {
    fileprivate func dialogField(_ marks: DialogMarks) -> DialogField {
        let shown = prompt ?? label as? Text
        return DialogField(placeholder: shown?.resolvedContent(in: marks.environment) ?? "", text: text,
                           secure: true, marks: marks)
    }
}

@MainActor private protocol DialogTitled { var titleView: any View { get } }
extension Label: DialogTitled { fileprivate var titleView: any View { title } }
extension HStack: DialogTitled { fileprivate var titleView: any View { content } }
extension VStack: DialogTitled { fileprivate var titleView: any View { content } }
extension ZStack: DialogTitled { fileprivate var titleView: any View { content } }

@MainActor private protocol DialogDisabling {
    var wrappedView: any View { get }
    var disablesContent: Bool { get }
}
extension AppearanceEffectView: DialogDisabling {
    fileprivate var wrappedView: any View { content }
    fileprivate var disablesContent: Bool {
        if case .disabled(true) = effect { return true }
        return false
    }
}

@MainActor private protocol DialogEnvironment {
    var wrappedView: any View { get }
    func set(_ environment: inout EnvironmentValues)
}
extension EnvironmentView: DialogEnvironment {
    fileprivate var wrappedView: any View { content }
    fileprivate func set(_ environment: inout EnvironmentValues) { transform(&environment[keyPath: keyPath]) }
}
extension EnvironmentValueView: DialogEnvironment {
    fileprivate var wrappedView: any View { content }
    fileprivate func set(_ environment: inout EnvironmentValues) { environment[keyPath: keyPath] = value }
}

@MainActor private protocol DialogModified {
    var wrappedView: any View { get }
    var dialogModifier: Any { get }
}
extension ModifiedContent: DialogModified where Content: View, Modifier: ViewModifier {
    fileprivate var wrappedView: any View { content }
    fileprivate var dialogModifier: Any { modifier }
}

extension ChangeView: DialogObserver {
    var wrappedView: any View { content }
    func change(from previous: any DialogObserver) -> (() -> Void)? {
        if initial { nashiUnimplemented("View.onChange(of:initial:_:) in a dialog") }
        guard let previous = previous as? Self, previous.value != value else { return nil }
        let callback = usesPreviousAction ? previous.action : action
        let (old, new) = (previous.value, value)
        return { callback(old, new) }
    }
}

@MainActor private protocol DialogWrapper { var wrappedView: any View { get } }
extension LayoutModifierView: DialogWrapper { fileprivate var wrappedView: any View { content } }
// `focused` does nothing in an alert on iOS.
extension FocusedView: DialogWrapper { fileprivate var wrappedView: any View { content } }
extension AppearanceView: DialogWrapper { fileprivate var wrappedView: any View { content } }
extension PreferenceView: DialogWrapper { fileprivate var wrappedView: any View { content } }
extension StyleLayoutView: DialogWrapper { fileprivate var wrappedView: any View { content } }
