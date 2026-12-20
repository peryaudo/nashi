// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_fern_ravine(_ r: Recorder) {
    r.record("isNever", Group<WindowGroup<EmptyView>>.Body.self == Never.self)
}
