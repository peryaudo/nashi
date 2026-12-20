// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewBuilder_buildIf_unconstrained(_ r: Recorder) {
    func reference<T>(_ value: T?) -> T? { ViewBuilder.buildIf(value) }
    let typed = { () -> Int? in reference(7) }
    _ = typed
    r.record("compiles", true)
}
