// SPDX-License-Identifier: Apache-2.0

// Declaration inventory: docs/spec/SwiftUI/TextFields.md.

import Foundation
import UIKit
internal import NashiRuntime

public struct TextField<Label>: View where Label : View {
    public var body: Never { nashiUnimplemented("TextField.body") }
}

extension TextField {
    public nonisolated init(text: Binding<String>, prompt: Text? = nil, @ViewBuilder label: () -> Label) {
        nashiUnimplemented("TextField.init(text:prompt:label:)")
    }
    public nonisolated init(text: Binding<String>, prompt: Text? = nil, axis: Axis, @ViewBuilder label: () -> Label) {
        nashiUnimplemented("TextField.init(text:prompt:axis:label:)")
    }
}

extension TextField where Label == Text {
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>) {
        nashiUnimplemented("TextField.init(_:text:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>) where S : StringProtocol {
        nashiUnimplemented("TextField.init(_:text:)")
    }
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>, prompt: Text?) {
        nashiUnimplemented("TextField.init(_:text:prompt:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>, prompt: Text?) where S : StringProtocol {
        nashiUnimplemented("TextField.init(_:text:prompt:)")
    }
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>, axis: Axis) {
        nashiUnimplemented("TextField.init(_:text:axis:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>, axis: Axis) where S : StringProtocol {
        nashiUnimplemented("TextField.init(_:text:axis:)")
    }
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>, prompt: Text?, axis: Axis) {
        nashiUnimplemented("TextField.init(_:text:prompt:axis:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>, prompt: Text?, axis: Axis) where S : StringProtocol {
        nashiUnimplemented("TextField.init(_:text:prompt:axis:)")
    }
}

public struct SecureField<Label>: View where Label : View {
    public var body: Never { nashiUnimplemented("SecureField.body") }
}

extension SecureField {
    public nonisolated init(text: Binding<String>, prompt: Text? = nil, @ViewBuilder label: () -> Label) {
        nashiUnimplemented("SecureField.init(text:prompt:label:)")
    }
}

extension SecureField where Label == Text {
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>) {
        nashiUnimplemented("SecureField.init(_:text:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>) where S : StringProtocol {
        nashiUnimplemented("SecureField.init(_:text:)")
    }
    public nonisolated init(_ titleKey: LocalizedStringKey, text: Binding<String>, prompt: Text?) {
        nashiUnimplemented("SecureField.init(_:text:prompt:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, text: Binding<String>, prompt: Text?) where S : StringProtocol {
        nashiUnimplemented("SecureField.init(_:text:prompt:)")
    }
}

@frozen public enum Axis: Hashable, CaseIterable, Sendable, BitwiseCopyable, CustomStringConvertible {
    case horizontal, vertical

    public var description: String { nashiUnimplemented("Axis.description") }
}

public protocol TextFieldStyle {}

public struct DefaultTextFieldStyle: TextFieldStyle {
    public init() { nashiUnimplemented("DefaultTextFieldStyle.init()") }
}

public struct PlainTextFieldStyle: TextFieldStyle {
    public init() { nashiUnimplemented("PlainTextFieldStyle.init()") }
}

public struct RoundedBorderTextFieldStyle: TextFieldStyle {
    public init() { nashiUnimplemented("RoundedBorderTextFieldStyle.init()") }
}

extension TextFieldStyle where Self == DefaultTextFieldStyle {
    public static var automatic: DefaultTextFieldStyle { nashiUnimplemented("TextFieldStyle.automatic") }
}

extension TextFieldStyle where Self == PlainTextFieldStyle {
    public static var plain: PlainTextFieldStyle { nashiUnimplemented("TextFieldStyle.plain") }
}

extension TextFieldStyle where Self == RoundedBorderTextFieldStyle {
    public static var roundedBorder: RoundedBorderTextFieldStyle { nashiUnimplemented("TextFieldStyle.roundedBorder") }
}

public struct SubmitLabel: Sendable {
    public static var `continue`: SubmitLabel { nashiUnimplemented("SubmitLabel.continue") }
    public static var done: SubmitLabel { nashiUnimplemented("SubmitLabel.done") }
    public static var go: SubmitLabel { nashiUnimplemented("SubmitLabel.go") }
    public static var join: SubmitLabel { nashiUnimplemented("SubmitLabel.join") }
    public static var next: SubmitLabel { nashiUnimplemented("SubmitLabel.next") }
    public static var `return`: SubmitLabel { nashiUnimplemented("SubmitLabel.return") }
    public static var route: SubmitLabel { nashiUnimplemented("SubmitLabel.route") }
    public static var search: SubmitLabel { nashiUnimplemented("SubmitLabel.search") }
    public static var send: SubmitLabel { nashiUnimplemented("SubmitLabel.send") }
}

public struct SubmitTriggers: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { nashiUnimplemented("SubmitTriggers.init(rawValue:)") }

    public static let text: SubmitTriggers = { nashiUnimplemented("SubmitTriggers.text") }()
    public static let search: SubmitTriggers = { nashiUnimplemented("SubmitTriggers.search") }()
}

public struct TextInputAutocapitalization: Sendable {
    public static var never: TextInputAutocapitalization { nashiUnimplemented("TextInputAutocapitalization.never") }
    public static var words: TextInputAutocapitalization { nashiUnimplemented("TextInputAutocapitalization.words") }
    public static var sentences: TextInputAutocapitalization { nashiUnimplemented("TextInputAutocapitalization.sentences") }
    public static var characters: TextInputAutocapitalization { nashiUnimplemented("TextInputAutocapitalization.characters") }

    public init?(_ type: UITextAutocapitalizationType) { nashiUnimplemented("TextInputAutocapitalization.init(_:)") }
}

@frozen @propertyWrapper public struct FocusState<Value>: DynamicProperty where Value : Hashable {
    @frozen @propertyWrapper public struct Binding {
        public var wrappedValue: Value {
            get { nashiUnimplemented("FocusState.Binding.wrappedValue") }
            nonmutating set { nashiUnimplemented("FocusState.Binding.wrappedValue") }
        }
        public var projectedValue: FocusState<Value>.Binding { nashiUnimplemented("FocusState.Binding.projectedValue") }
    }

    public var wrappedValue: Value {
        get { nashiUnimplemented("FocusState.wrappedValue") }
        nonmutating set { nashiUnimplemented("FocusState.wrappedValue") }
    }
    public var projectedValue: FocusState<Value>.Binding { nashiUnimplemented("FocusState.projectedValue") }

    public init() where Value == Bool { nashiUnimplemented("FocusState.init()") }
    public init<T>() where Value == T?, T : Hashable { nashiUnimplemented("FocusState.init()") }
}

public extension View {
    nonisolated func textFieldStyle<S>(_ style: S) -> some View where S : TextFieldStyle {
        nashiUnimplemented("View.textFieldStyle(_:)")
    }
    nonisolated func submitLabel(_ submitLabel: SubmitLabel) -> some View {
        nashiUnimplemented("View.submitLabel(_:)")
    }
    nonisolated func onSubmit(of triggers: SubmitTriggers = .text, _ action: @escaping () -> Void) -> some View {
        nashiUnimplemented("View.onSubmit(of:_:)")
    }
    nonisolated func keyboardType(_ type: UIKeyboardType) -> some View {
        nashiUnimplemented("View.keyboardType(_:)")
    }
    nonisolated func textInputAutocapitalization(_ autocapitalization: TextInputAutocapitalization?) -> some View {
        nashiUnimplemented("View.textInputAutocapitalization(_:)")
    }
    nonisolated func focused(_ condition: FocusState<Bool>.Binding) -> some View {
        nashiUnimplemented("View.focused(_:)")
    }
    nonisolated func focused<Value>(_ binding: FocusState<Value>.Binding, equals value: Value) -> some View where Value : Hashable {
        nashiUnimplemented("View.focused(_:equals:)")
    }
}
