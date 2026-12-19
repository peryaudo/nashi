// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_EnvironmentKey(_ r: Recorder) {
    let _: (any SwiftUI.EnvironmentKey).Type = (any SwiftUI.EnvironmentKey).self
    r.record("compiles", true)
}
