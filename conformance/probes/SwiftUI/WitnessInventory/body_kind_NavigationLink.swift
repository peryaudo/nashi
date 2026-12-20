// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_body_kind_NavigationLink(_ r: Recorder) {
    r.record("isNever", NavigationLink<Text, Text>.Body.self == Never.self)
}
