// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_violet_glade(_ r: Recorder) {
    r.record("isNever", WindowGroup<EmptyView>.Body.self == Never.self)
}
