// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_reed_marsh(_ r: Recorder) {
    r.record("isNever", Toggle<EmptyView>.Body.self == Never.self)
}
