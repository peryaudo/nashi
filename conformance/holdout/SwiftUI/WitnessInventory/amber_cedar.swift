// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_amber_cedar(_ r: Recorder) {
    r.record("isNever", Button<EmptyView>.Body.self == Never.self)
}
