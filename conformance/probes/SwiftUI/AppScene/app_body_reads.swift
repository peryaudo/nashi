// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
private struct ReadApp: App {
    static var constructions = 0
    static var evaluations = 0

    init() { Self.constructions += 1 }
    var body: WindowGroup<EmptyView> {
        Self.evaluations += 1
        return WindowGroup { EmptyView() }
    }
}

@MainActor
func probe_SwiftUI_AppScene_app_body_reads(_ r: Recorder) {
    ReadApp.constructions = 0
    ReadApp.evaluations = 0
    defer {
        ReadApp.constructions = 0
        ReadApp.evaluations = 0
    }
    let value = ReadApp()
    r.record("created", [ReadApp.constructions, ReadApp.evaluations])
    let first = value.body
    r.record("firstRead", [ReadApp.constructions, ReadApp.evaluations])
    let second = value.body
    r.record("secondRead", [ReadApp.constructions, ReadApp.evaluations])
    withExtendedLifetime((first, second)) {}
}
