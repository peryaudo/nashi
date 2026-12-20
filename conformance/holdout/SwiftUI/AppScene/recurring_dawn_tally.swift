// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
private struct RepeatedReadApp: App {
    static var constructions = 0
    static var evaluations = 0

    init() { Self.constructions += 1 }
    var body: WindowGroup<Color> {
        Self.evaluations += 1
        return WindowGroup { Color.clear }
    }
}

@MainActor
func probe_SwiftUI_AppScene_recurring_dawn_tally(_ r: Recorder) {
    RepeatedReadApp.constructions = 0
    RepeatedReadApp.evaluations = 0
    defer {
        RepeatedReadApp.constructions = 0
        RepeatedReadApp.evaluations = 0
    }
    let value = RepeatedReadApp()
    r.record("initial", [RepeatedReadApp.constructions, RepeatedReadApp.evaluations])
    for index in 1...3 {
        let group = value.body
        r.record(String(index), [RepeatedReadApp.constructions, RepeatedReadApp.evaluations])
        withExtendedLifetime(group) {}
    }
}
