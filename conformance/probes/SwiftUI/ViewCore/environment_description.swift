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
func probe_SwiftUI_ViewCore_environment_description(_ r: Recorder) {
    var values = EnvironmentValues()
    r.record("emptyDescription", values.description.isEmpty)
    values.probeNumber = 22
    r.record("customDescriptionEmpty", values.description.isEmpty)
}
