// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_List_compile_section_header(_ r: Recorder) {
    let reference = {
        let _: Section<Text, Text, EmptyView> = Section { Text("row") } header: { Text("header") }
    }
    _ = reference
    r.record("compiles", true)
}
