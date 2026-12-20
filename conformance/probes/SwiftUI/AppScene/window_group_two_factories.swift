// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AppScene_window_group_two_factories(_ r: Recorder) {
    var firstCalls = 0
    var secondCalls = 0
    let first = WindowGroup(makeContent: {
        firstCalls += 1
        return EmptyView()
    })
    let second = WindowGroup(makeContent: {
        secondCalls += 1
        return Color.clear
    })
    r.record("initial", [firstCalls, secondCalls])
    ProbeRunLoop.turn(4)
    r.record("afterTurns", [firstCalls, secondCalls])
    withExtendedLifetime((first, second)) {}
}
