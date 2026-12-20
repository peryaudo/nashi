// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AppScene_window_group_trailing_closure(_ r: Recorder) {
    var calls = 0
    let group = WindowGroup {
        calls += 1
        return EmptyView()
    }
    r.record("afterInit", calls)
    ProbeRunLoop.turn(3)
    r.record("afterTurns", calls)
    withExtendedLifetime(group) {}
}
