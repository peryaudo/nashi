// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_linen_basket(_ r: Recorder) {
    r.record("isNever", NavigationStack<[Int], EmptyView>.Body.self == Never.self)
}
