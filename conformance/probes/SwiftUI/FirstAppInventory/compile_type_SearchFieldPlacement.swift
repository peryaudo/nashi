// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_SearchFieldPlacement(_ r: Recorder) {
    _ = SearchFieldPlacement.self
    r.record("compiles", true)
}
