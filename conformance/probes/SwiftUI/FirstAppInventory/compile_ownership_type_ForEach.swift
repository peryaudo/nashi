// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_ForEach(_ r: Recorder) {
    _ = SwiftUI.ForEach<[Int], Int, SwiftUI.EmptyView>.self
    r.record("compiles", true)
}
