// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_teal_brook(_ r: Recorder) {
    r.record("isNever", TupleView<(EmptyView, Text)>.Body.self == Never.self)
}
