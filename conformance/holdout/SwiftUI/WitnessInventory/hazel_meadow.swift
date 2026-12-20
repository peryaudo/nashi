// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_hazel_meadow(_ r: Recorder) {
    r.record("isNever", HStack<EmptyView>.Body.self == Never.self)
}
