// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_nectar_blossom(_ r: Recorder) {
    r.record("isNever", ProgressView<EmptyView, EmptyView>.Body.self == Never.self)
}
