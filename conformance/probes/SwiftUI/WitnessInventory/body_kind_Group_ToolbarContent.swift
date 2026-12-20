// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_body_kind_Group_ToolbarContent(_ r: Recorder) {
    r.record("isNever", Group<ToolbarItem<Void, Text>>.Body.self == Never.self)
}
