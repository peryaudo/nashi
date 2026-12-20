// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_inset_kind_Rectangle(_ r: Recorder) {
    r.record("sameType", Rectangle.InsetShape.self == Rectangle.self)
}
