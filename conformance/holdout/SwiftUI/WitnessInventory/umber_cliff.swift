// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_umber_cliff(_ r: Recorder) {
    r.record("isNever", VStack<EmptyView>.Body.self == Never.self)
}
