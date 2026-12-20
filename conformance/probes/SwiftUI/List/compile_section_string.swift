// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_List_compile_section_string(_ r: Recorder) {
    let reference = {
        let title = String("header")
        let _: Section<Text, Text, EmptyView> = Section(title) { Text("row") }
    }
    _ = reference
    r.record("compiles", true)
}
