// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AppScene_quiet_embryo_tally(_ r: Recorder) {
    var count = 0
    let value = WindowGroup {
        count += 1
        return Color.clear
    }
    r.record("initial", count)
    ProbeRunLoop.turn(5)
    r.record("settled", count)
    withExtendedLifetime(value) {}
}
