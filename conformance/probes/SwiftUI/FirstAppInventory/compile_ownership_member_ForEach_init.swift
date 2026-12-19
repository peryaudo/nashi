// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_ForEach_init(_ r: Recorder) {
    let reference = { SwiftUI.ForEach([1], id: \.self) { _ in SwiftUI.EmptyView() } }
    _ = reference
    r.record("compiles", true)
}
