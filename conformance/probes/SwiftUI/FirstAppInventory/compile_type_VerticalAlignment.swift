// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_VerticalAlignment(_ r: Recorder) {
    _ = VerticalAlignment.self
    r.record("compiles", true)
}
