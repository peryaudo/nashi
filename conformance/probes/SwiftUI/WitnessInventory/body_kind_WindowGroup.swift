// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_body_kind_WindowGroup(_ r: Recorder) {
    r.record("isNever", WindowGroup<Text>.Body.self == Never.self)
}
