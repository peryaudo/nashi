// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_body_kind_Image(_ r: Recorder) {
    r.record("isNever", Image.Body.self == Never.self)
}
