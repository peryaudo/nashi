// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_body_kind_Section(_ r: Recorder) {
    r.record("isNever", Section<Text, Text, Text>.Body.self == Never.self)
}
