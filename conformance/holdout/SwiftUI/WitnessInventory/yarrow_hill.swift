// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_yarrow_hill(_ r: Recorder) {
    r.record("isNever", Optional<EmptyView>.Body.self == Never.self)
}
