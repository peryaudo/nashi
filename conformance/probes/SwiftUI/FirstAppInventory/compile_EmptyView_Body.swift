// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_EmptyView_Body(_ r: Recorder) {
    let _: Never.Type = EmptyView.Body.self
    r.record("compiles", true)
}
