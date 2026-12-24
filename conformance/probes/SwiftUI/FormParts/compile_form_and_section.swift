// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FormParts_compile_form_and_section(_ r: Recorder) {
    let reference = { @MainActor in
        let form: Form<Text> = Form { Text("row") }
        _ = form.body
        let mixed = Form {
            Section("key") { Text("row") }
            Section(String("string")) { Text("row") }
            Section { Text("row") } header: { Text("header") }
            Text("loose")
        }
        _ = mixed
    }
    _ = reference
    r.record("compiles", true)
}
