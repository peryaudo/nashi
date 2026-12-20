// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_body_kind_ForEach(_ r: Recorder) {
    r.record("isNever", ForEach<[Int], Int, Text>.Body.self == Never.self)
}
