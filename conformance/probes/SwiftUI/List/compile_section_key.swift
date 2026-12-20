// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_List_compile_section_key(_ r: Recorder) {
    let reference = {
        let key: LocalizedStringKey = "header"
        let _: Section<Text, Text, EmptyView> = Section(key) { Text("row") }
    }
    _ = reference
    r.record("compiles", true)
}
