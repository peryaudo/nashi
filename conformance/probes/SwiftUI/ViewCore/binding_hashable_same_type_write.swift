// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_binding_hashable_same_type_write(_ r: Recorder) {
    var value = "original"
    var sets = 0
    let base = Binding(get: { value }, set: { sets += 1; value = $0 })
    let erased: Binding<AnyHashable> = Binding(base)
    erased.wrappedValue = AnyHashable("other")
    r.record("base", value)
    r.record("sets", sets)
    r.record("readBack", erased.wrappedValue == AnyHashable("other"))
}
