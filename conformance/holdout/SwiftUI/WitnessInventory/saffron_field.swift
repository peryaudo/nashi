// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_saffron_field(_ r: Recorder) {
    r.record("isNever", ToolbarItem<String, EmptyView>.Body.self == Never.self)
}
