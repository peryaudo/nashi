// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_compile_child_behavior(_ r: Recorder) {
    func requireHashable<T: Hashable>(_ type: T.Type) {}
    requireHashable(AccessibilityChildBehavior.self)
    let behaviors: [AccessibilityChildBehavior] = [.ignore, .combine, .contain]
    var hasher = Hasher()
    behaviors[0].hash(into: &hasher)
    let _: Int = behaviors[1].hashValue
    let _: Bool = behaviors[1] == behaviors[2]
    r.record("compiles", true)
}
