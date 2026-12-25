// SPDX-License-Identifier: Apache-2.0

// What an alert or a confirmation dialog shows, read from its views (docs/spec/SwiftUI/Dialogs.md,
// "Target behavior").
import Foundation
internal import NashiRuntime

internal enum DialogKind {
    case alert, confirmation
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
}

internal struct DialogContent {
    var title: String?
    var message: String?
    var actions: [DialogAction] = []
    var fields: [DialogField] = []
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
        if let message, let text = firstText(message)?.resolvedContent(in: environment), !text.isEmpty {
            result.message = text
        }
        if let actions { read(actions, enabled: true, environment: environment, into: &result) }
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

    @MainActor private func read(_ view: any View, enabled: Bool, environment: EnvironmentValues,
                                 into result: inout DialogContent) {
        func add(_ label: any View, role: ButtonRole? = nil, run: @escaping @MainActor () -> Void = {}) {
            guard let title = firstText(label)?.resolvedContent(in: environment) else { return }
            result.actions.append(DialogAction(title: title, role: role, enabled: enabled, run: run))
        }
        if let button = view as? any DialogButton {
            add(button.dialogLabel, role: button.dialogRole, run: button.dialogAction)
        } else if let field = view as? any DialogInput {
            result.fields.append(field.dialogField(in: environment))
        } else if let toggle = view as? any DialogToggle {
            // An alert shows the label of a toggle and a loose text as buttons; a dialog leaves them out.
            if kind == .alert { add(toggle.dialogLabel) }
        } else if let text = view as? Text {
            if kind == .alert { add(text) }
        } else if let effect = view as? any DialogDisabling {
            read(effect.wrappedView, enabled: enabled && !effect.disablesContent, environment: environment, into: &result)
        } else if let container = view as? any ContainerView {
            for child in container.children() { read(child.view, enabled: enabled, environment: environment, into: &result) }
        } else if let wrapper = view as? any DialogWrapper {
            read(wrapper.wrappedView, enabled: enabled, environment: environment, into: &result)
        } else if let body = bodyOrNothing(view, of: "action") {
            read(body, enabled: enabled, environment: environment, into: &result)
        }
    }

    @MainActor private func firstText(_ view: any View) -> Text? {
        if let text = view as? Text { return text }
        if let label = view as? any DialogTitled { return firstText(label.titleView) }
        if let container = view as? any ContainerView {
            return container.children().lazy.compactMap { firstText($0.view) }.first
        }
        if let effect = view as? any DialogDisabling { return firstText(effect.wrappedView) }
        if let wrapper = view as? any DialogWrapper { return firstText(wrapper.wrappedView) }
        return bodyOrNothing(view, of: "label").flatMap { firstText($0) }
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

@MainActor private protocol DialogInput { func dialogField(in environment: EnvironmentValues) -> DialogField }
extension TextField: DialogInput {
    fileprivate func dialogField(in environment: EnvironmentValues) -> DialogField {
        let shown = prompt ?? label as? Text
        return DialogField(placeholder: shown?.resolvedContent(in: environment) ?? "", text: text, secure: false)
    }
}
extension SecureField: DialogInput {
    fileprivate func dialogField(in environment: EnvironmentValues) -> DialogField {
        let shown = prompt ?? label as? Text
        return DialogField(placeholder: shown?.resolvedContent(in: environment) ?? "", text: text, secure: true)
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

@MainActor private protocol DialogWrapper { var wrappedView: any View { get } }
extension LayoutModifierView: DialogWrapper { fileprivate var wrappedView: any View { content } }
extension AppearanceView: DialogWrapper { fileprivate var wrappedView: any View { content } }
extension EnvironmentView: DialogWrapper { fileprivate var wrappedView: any View { content } }
extension EnvironmentValueView: DialogWrapper { fileprivate var wrappedView: any View { content } }
extension PreferenceView: DialogWrapper { fileprivate var wrappedView: any View { content } }
extension StyleLayoutView: DialogWrapper { fileprivate var wrappedView: any View { content } }
