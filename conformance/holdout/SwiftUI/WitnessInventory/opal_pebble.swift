// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_opal_pebble(_ r: Recorder) {
    r.record("isNever", Section<EmptyView, Text, EmptyView>.Body.self == Never.self)
}
