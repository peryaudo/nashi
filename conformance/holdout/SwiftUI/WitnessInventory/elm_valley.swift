// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_elm_valley(_ r: Recorder) {
    r.record("isNever", Group<EmptyView>.Body.self == Never.self)
}
