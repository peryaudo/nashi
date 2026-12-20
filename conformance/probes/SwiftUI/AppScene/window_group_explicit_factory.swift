// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AppScene_window_group_explicit_factory(_ r: Recorder) {
    var calls = 0
    let group = WindowGroup(makeContent: {
        calls += 1
        return Color.clear
    })
    r.record("afterInit", calls)
    ProbeRunLoop.turn(2)
    r.record("afterTurns", calls)
    withExtendedLifetime(group) {}
}
