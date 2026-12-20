// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_copper_lantern(_ r: Recorder) {
    r.record("isNever", ForEach<[String], String, EmptyView>.Body.self == Never.self)
}
