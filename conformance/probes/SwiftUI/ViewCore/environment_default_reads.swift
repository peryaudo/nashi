// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


private struct CountKey: EnvironmentKey {
    nonisolated(unsafe) static var reads = 0
    static var defaultValue: Int { reads += 1; return 4 }
}

@MainActor
func probe_SwiftUI_ViewCore_environment_default_reads(_ r: Recorder) {
    let previous = CountKey.reads
    CountKey.reads = 0
    defer { CountKey.reads = previous }
    var values = EnvironmentValues()
    r.record("initial", CountKey.reads)
    r.record("first", values[CountKey.self])
    r.record("firstCount", CountKey.reads)
    r.record("second", values[CountKey.self])
    r.record("secondCount", CountKey.reads)
    values[CountKey.self] = 8
    r.record("setValue", values[CountKey.self])
    r.record("setCount", CountKey.reads)
}
