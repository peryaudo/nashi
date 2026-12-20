// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_willow_pond(_ r: Recorder) {
    r.record("isNever", ZStack<EmptyView>.Body.self == Never.self)
}
