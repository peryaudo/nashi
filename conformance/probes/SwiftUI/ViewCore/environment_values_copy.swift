// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct NumberKey: EnvironmentKey {
    static let defaultValue = 13
}
private struct OtherKey: EnvironmentKey {
    static let defaultValue = 27
}
private extension EnvironmentValues {
    var probeNumber: Int {
        get { self[NumberKey.self] }
        set { self[NumberKey.self] = newValue }
    }
    var probeOther: Int {
        get { self[OtherKey.self] }
        set { self[OtherKey.self] = newValue }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_environment_values_copy(_ r: Recorder) {
    var first = EnvironmentValues()
    r.record("default", first.probeNumber)
    first.probeNumber = 21
    var second = first
    second.probeNumber = 33
    r.record("first", first.probeNumber)
    r.record("second", second.probeNumber)
    r.record("other", second.probeOther)
}
