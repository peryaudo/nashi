// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_kelp_lagoon(_ r: Recorder) {
    r.record("isNever", NavigationLink<EmptyView, Text>.Body.self == Never.self)
}
