// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_dawn_harbor(_ r: Recorder) {
    r.record("isNever", GeometryReader<EmptyView>.Body.self == Never.self)
}
