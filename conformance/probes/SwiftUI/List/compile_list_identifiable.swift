// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_List_compile_list_identifiable(_ r: Recorder) {
    let reference = {
        struct Item: Identifiable { let id: Int }
        let _: List<Never, ForEach<[Item], Int, EmptyView>> = List([Item(id: 1)]) { _ in EmptyView() }
    }
    _ = reference
    r.record("compiles", true)
}
