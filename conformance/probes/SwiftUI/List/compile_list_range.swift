// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_List_compile_list_range(_ r: Recorder) {
    let reference = {
        let _: List<Never, ForEach<Range<Int>, Int, EmptyView>> = List(0..<3) { _ in EmptyView() }
    }
    _ = reference
    r.record("compiles", true)
}
