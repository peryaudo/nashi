// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_Transaction(_ r: Recorder) {
    let _: SwiftUI.Transaction.Type = SwiftUI.Transaction.self
    r.record("compiles", true)
}
