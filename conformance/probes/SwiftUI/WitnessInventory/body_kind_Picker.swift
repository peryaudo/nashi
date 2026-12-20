// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_body_kind_Picker(_ r: Recorder) {
    r.record("isNever", Picker<Text, Int, Text>.Body.self == Never.self)
}
