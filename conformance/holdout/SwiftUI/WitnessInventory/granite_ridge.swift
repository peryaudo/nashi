// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_granite_ridge(_ r: Recorder) {
    r.record("isNever", Group<ToolbarItem<Void, EmptyView>>.Body.self == Never.self)
}
