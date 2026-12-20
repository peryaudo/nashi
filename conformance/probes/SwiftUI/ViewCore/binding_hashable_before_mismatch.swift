// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_binding_hashable_before_mismatch(_ r: Recorder) {
    var value = 7
    let base = Binding(get: { value }, set: { value = $0 })
    let erased: Binding<AnyHashable> = Binding(base)
    let candidate = AnyHashable("other")
    r.record("current", erased.wrappedValue == AnyHashable(7))
    r.record("candidateMatches", candidate == erased.wrappedValue)
    r.record("candidateCanBeAssigned", candidate.base is Int)
    r.record("base", value)
}
