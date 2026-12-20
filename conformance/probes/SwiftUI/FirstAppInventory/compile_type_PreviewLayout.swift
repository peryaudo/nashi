// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_PreviewLayout(_ r: Recorder) {
    _ = PreviewLayout.self
    r.record("compiles", true)
}
