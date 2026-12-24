// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FormParts_compile_labeled_content(_ r: Recorder) {
    let reference = { @MainActor in
        let title = String("title")
        let value = String("value")
        let resource = LocalizedStringResource("resource")
        let _: LabeledContent<Text, Text> = LabeledContent("a", value: "b")
        let _: LabeledContent<Text, Text> = LabeledContent(title, value: value)
        let _: LabeledContent<Text, Text> = LabeledContent("a", value: value)
        let _: LabeledContent<Text, Text> = LabeledContent(resource, value: value)
        let _: LabeledContent<Text, Text> = LabeledContent("a", value: 0.5, format: .percent)
        let _: LabeledContent<Text, Text> = LabeledContent(title, value: 5, format: .number)
        let _: LabeledContent<Text, Text> = LabeledContent(resource, value: 5, format: .number)
        let _: LabeledContent<Text, Color> = LabeledContent("a") { Color.red }
        let _: LabeledContent<Text, Color> = LabeledContent(title) { Color.red }
        let _: LabeledContent<Text, Color> = LabeledContent(resource) { Color.red }
        let both = LabeledContent { Color.red } label: { Color.blue }
        _ = both.body
    }
    _ = reference
    r.record("compiles", true)
}
