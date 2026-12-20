// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_Alignment(_ r: Recorder) {
    _ = Alignment.self
    r.record("compiles", true)
}
