// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_Environment(_ r: Recorder) {
    _ = SwiftUI.Environment<Int>.self
    r.record("compiles", true)
}
