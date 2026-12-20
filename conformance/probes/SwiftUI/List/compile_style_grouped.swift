// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_List_compile_style_grouped(_ r: Recorder) {
    let reference = {
        let _: GroupedListStyle = .grouped
        let _: any View = List { EmptyView() }.listStyle(.grouped)
        let _: any View = List { EmptyView() }.listStyle(GroupedListStyle())
    }
    _ = reference
    r.record("compiles", true)
}
