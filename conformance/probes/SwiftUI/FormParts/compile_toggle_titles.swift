// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FormParts_compile_toggle_titles(_ r: Recorder) {
    let reference = { @MainActor in
        let title = String("title")
        let resource = LocalizedStringResource("resource")
        let isOn: Binding<Bool> = .constant(true)
        let _: Toggle<Text> = Toggle("a", isOn: isOn)
        let _: Toggle<Text> = Toggle(title, isOn: isOn)
        let _: Toggle<Text> = Toggle(resource, isOn: isOn)
        let _: Toggle<Label<Text, Image>> = Toggle("a", systemImage: "trash", isOn: isOn)
        let _: Toggle<Label<Text, Image>> = Toggle(title, systemImage: "trash", isOn: isOn)
        let _: Toggle<Label<Text, Image>> = Toggle(resource, systemImage: "trash", isOn: isOn)
    }
    _ = reference
    r.record("compiles", true)
}
