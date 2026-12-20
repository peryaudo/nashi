// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_inset_kind_RoundedRectangle(_ r: Recorder) {
    r.record("sameType", RoundedRectangle.InsetShape.self == RoundedRectangle.self)
}
