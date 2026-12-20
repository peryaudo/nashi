// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_ContentMode(_ r: Recorder) {
    _ = ContentMode.self
    r.record("compiles", true)
}
