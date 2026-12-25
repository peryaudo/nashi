// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FormParts_compile_content_unavailable(_ r: Recorder) {
    let reference = { @MainActor in
        let title = String("title")
        let resource = LocalizedStringResource("resource")
        let text = Text("description")
        let _: ContentUnavailableView<Label<Text, Image>, Text?, EmptyView> = ContentUnavailableView("a", systemImage: "trash")
        let _: ContentUnavailableView<Label<Text, Image>, Text?, EmptyView> = ContentUnavailableView(title, systemImage: "trash", description: text)
        let _: ContentUnavailableView<Label<Text, Image>, Text?, EmptyView> = ContentUnavailableView(resource, systemImage: "trash")
        let _: ContentUnavailableView<Label<Text, Image>, Text?, EmptyView> = ContentUnavailableView("a", image: "b", description: text)
        let _: ContentUnavailableView<Label<Text, Image>, Text?, EmptyView> = ContentUnavailableView(title, image: "b")
        let _: ContentUnavailableView<Label<Text, Image>, Text?, EmptyView> = ContentUnavailableView(resource, image: "b")
        let full = ContentUnavailableView { Text("label") } description: { Text("description") } actions: { Button(action: {}) { Text("go") } }
        _ = full.body
        let _: ContentUnavailableView<Text, EmptyView, EmptyView> = ContentUnavailableView { Text("label") }
        let _: ContentUnavailableView<SearchUnavailableContent.Label, SearchUnavailableContent.Description, SearchUnavailableContent.Actions> = ContentUnavailableView.search
        let _: ContentUnavailableView<SearchUnavailableContent.Label, SearchUnavailableContent.Description, SearchUnavailableContent.Actions> = ContentUnavailableView.search(text: title)
        @MainActor func bodies(_ label: SearchUnavailableContent.Label, _ description: SearchUnavailableContent.Description,
                               _ actions: SearchUnavailableContent.Actions) {
            func view(_ value: some View) {}
            view(label.body)
            view(description.body)
            view(actions.body)
        }
        _ = bodies
    }
    _ = reference
    r.record("compiles", true)
}
