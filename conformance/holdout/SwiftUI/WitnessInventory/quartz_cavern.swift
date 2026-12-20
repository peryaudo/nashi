// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_quartz_cavern(_ r: Recorder) {
    r.record("isNever", Slider<EmptyView, EmptyView>.Body.self == Never.self)
}
