// SPDX-License-Identifier: Apache-2.0

// Form, LabeledContent, titled toggles and ContentUnavailableView: docs/spec/SwiftUI/FormParts.md.

import Foundation
internal import NashiRuntime

// Give an opaque declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

// MARK: - Form

public nonisolated struct Form<Content>: View where Content : View {
    public nonisolated init(@ViewBuilder content: () -> Content) { nashiUnimplemented("Form.init(content:)") }
    public var body: some View { return nashiUnimplemented("Form.body", returning: EmptyView.self) }
}

// MARK: - LabeledContent

public nonisolated struct LabeledContent<Label, Content> {}

extension LabeledContent: View where Label : View, Content : View {
    public var body: some View { return nashiUnimplemented("LabeledContent.body", returning: EmptyView.self) }
}

extension LabeledContent where Label : View, Content : View {
    public nonisolated init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        nashiUnimplemented("LabeledContent.init(content:label:)")
    }
}

extension LabeledContent where Label == Text, Content : View {
    public nonisolated init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        nashiUnimplemented("LabeledContent.init(_:content:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, @ViewBuilder content: () -> Content) where S : StringProtocol {
        nashiUnimplemented("LabeledContent.init(_:content:)")
    }
    @_disfavoredOverload public nonisolated init(_ titleResource: LocalizedStringResource, @ViewBuilder content: () -> Content) {
        nashiUnimplemented("LabeledContent.init(_:content:)")
    }
}

extension LabeledContent where Label == Text, Content == Text {
    public nonisolated init<S>(_ titleKey: LocalizedStringKey, value: S) where S : StringProtocol {
        nashiUnimplemented("LabeledContent.init(_:value:)")
    }
    @_disfavoredOverload public nonisolated init<S1, S2>(_ title: S1, value: S2) where S1 : StringProtocol, S2 : StringProtocol {
        nashiUnimplemented("LabeledContent.init(_:value:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ titleResource: LocalizedStringResource, value: S) where S : StringProtocol {
        nashiUnimplemented("LabeledContent.init(_:value:)")
    }
    public nonisolated init<F>(_ titleKey: LocalizedStringKey, value: F.FormatInput, format: F)
    where F : FormatStyle, F.FormatInput : Equatable, F.FormatOutput == String {
        nashiUnimplemented("LabeledContent.init(_:value:format:)")
    }
    @_disfavoredOverload public nonisolated init<S, F>(_ title: S, value: F.FormatInput, format: F)
    where S : StringProtocol, F : FormatStyle, F.FormatInput : Equatable, F.FormatOutput == String {
        nashiUnimplemented("LabeledContent.init(_:value:format:)")
    }
    @_disfavoredOverload public nonisolated init<F>(_ titleResource: LocalizedStringResource, value: F.FormatInput, format: F)
    where F : FormatStyle, F.FormatInput : Equatable, F.FormatOutput == String {
        nashiUnimplemented("LabeledContent.init(_:value:format:)")
    }
}

// MARK: - Toggle with a title

extension Toggle where Label == Text {
    public nonisolated init(_ titleKey: LocalizedStringKey, isOn: Binding<Bool>) {
        nashiUnimplemented("Toggle.init(_:isOn:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, isOn: Binding<Bool>) where S : StringProtocol {
        nashiUnimplemented("Toggle.init(_:isOn:)")
    }
    @_disfavoredOverload public nonisolated init(_ titleResource: LocalizedStringResource, isOn: Binding<Bool>) {
        nashiUnimplemented("Toggle.init(_:isOn:)")
    }
}

extension Toggle where Label == SwiftUI.Label<Text, Image> {
    public nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, isOn: Binding<Bool>) {
        nashiUnimplemented("Toggle.init(_:systemImage:isOn:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, systemImage: String, isOn: Binding<Bool>) where S : StringProtocol {
        nashiUnimplemented("Toggle.init(_:systemImage:isOn:)")
    }
    @_disfavoredOverload public nonisolated init(_ titleResource: LocalizedStringResource, systemImage: String, isOn: Binding<Bool>) {
        nashiUnimplemented("Toggle.init(_:systemImage:isOn:)")
    }
}

// MARK: - ContentUnavailableView

public nonisolated struct ContentUnavailableView<Label, Description, Actions>: View
where Label : View, Description : View, Actions : View {
    public nonisolated init(@ViewBuilder label: () -> Label,
                            @ViewBuilder description: () -> Description = { EmptyView() },
                            @ViewBuilder actions: () -> Actions = { EmptyView() }) {
        nashiUnimplemented("ContentUnavailableView.init(label:description:actions:)")
    }
    public var body: some View { return nashiUnimplemented("ContentUnavailableView.body", returning: EmptyView.self) }
}

extension ContentUnavailableView where Label == SwiftUI.Label<Text, Image>, Description == Text?, Actions == EmptyView {
    public nonisolated init(_ title: LocalizedStringKey, systemImage name: String, description: Text? = nil) {
        nashiUnimplemented("ContentUnavailableView.init(_:systemImage:description:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, systemImage name: String, description: Text? = nil) where S : StringProtocol {
        nashiUnimplemented("ContentUnavailableView.init(_:systemImage:description:)")
    }
    @_disfavoredOverload public nonisolated init(_ title: LocalizedStringResource, systemImage name: String, description: Text? = nil) {
        nashiUnimplemented("ContentUnavailableView.init(_:systemImage:description:)")
    }
    public nonisolated init(_ title: LocalizedStringKey, image name: String, description: Text? = nil) {
        nashiUnimplemented("ContentUnavailableView.init(_:image:description:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, image name: String, description: Text? = nil) where S : StringProtocol {
        nashiUnimplemented("ContentUnavailableView.init(_:image:description:)")
    }
    @_disfavoredOverload public nonisolated init(_ title: LocalizedStringResource, image name: String, description: Text? = nil) {
        nashiUnimplemented("ContentUnavailableView.init(_:image:description:)")
    }
}

extension ContentUnavailableView where Label == SearchUnavailableContent.Label,
                                       Description == SearchUnavailableContent.Description,
                                       Actions == SearchUnavailableContent.Actions {
    public static var search: ContentUnavailableView<SearchUnavailableContent.Label, SearchUnavailableContent.Description, SearchUnavailableContent.Actions> {
        nashiUnimplemented("ContentUnavailableView.search")
    }
    public static func search(text: String) -> ContentUnavailableView<Label, Description, Actions> {
        nashiUnimplemented("ContentUnavailableView.search(text:)")
    }
}

public struct SearchUnavailableContent {
    public nonisolated struct Label: View {
        public var body: some View { return nashiUnimplemented("SearchUnavailableContent.Label.body", returning: EmptyView.self) }
    }
    public nonisolated struct Description: View {
        public var body: some View { return nashiUnimplemented("SearchUnavailableContent.Description.body", returning: EmptyView.self) }
    }
    public nonisolated struct Actions: View {
        public var body: some View { return nashiUnimplemented("SearchUnavailableContent.Actions.body", returning: EmptyView.self) }
    }
}
