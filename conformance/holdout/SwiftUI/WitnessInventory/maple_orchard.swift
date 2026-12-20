// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_maple_orchard(_ r: Recorder) {
    r.record("isNever", Picker<EmptyView, String, EmptyView>.Body.self == Never.self)
}
