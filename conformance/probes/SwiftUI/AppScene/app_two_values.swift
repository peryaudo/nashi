// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
private struct CountedApp: App {
    static var constructions = 0
    static var evaluations = 0

    init() { Self.constructions += 1 }
    var body: WindowGroup<Color> {
        Self.evaluations += 1
        return WindowGroup { Color.clear }
    }
}

@MainActor
func probe_SwiftUI_AppScene_app_two_values(_ r: Recorder) {
    CountedApp.constructions = 0
    CountedApp.evaluations = 0
    defer {
        CountedApp.constructions = 0
        CountedApp.evaluations = 0
    }
    let first = CountedApp()
    let second = CountedApp()
    r.record("created", [CountedApp.constructions, CountedApp.evaluations])
    let firstBody = first.body
    let secondBody = second.body
    r.record("read", [CountedApp.constructions, CountedApp.evaluations])
    withExtendedLifetime((firstBody, secondBody)) {}
}
