// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_body_kind_TupleView(_ r: Recorder) {
    r.record("isNever", TupleView<(Text, Text)>.Body.self == Never.self)
}
