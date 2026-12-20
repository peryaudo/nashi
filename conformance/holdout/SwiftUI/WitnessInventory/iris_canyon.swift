// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_iris_canyon(_ r: Recorder) {
    r.record("isNever", List<String, EmptyView>.Body.self == Never.self)
}
