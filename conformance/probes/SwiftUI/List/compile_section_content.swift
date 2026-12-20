// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_List_compile_section_content(_ r: Recorder) {
    let reference = {
        let _: Section<EmptyView, Text, EmptyView> = Section { Text("row") }
    }
    _ = reference
    r.record("compiles", true)
}
