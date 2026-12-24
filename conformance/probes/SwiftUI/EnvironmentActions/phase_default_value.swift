// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_EnvironmentActions_phase_default_value(_ r: Recorder) {
    var values = EnvironmentValues()
    r.record("initial", String(describing: values.scenePhase))
    values.scenePhase = .inactive
    r.record("written", String(describing: values.scenePhase))
    r.record("fresh", String(describing: EnvironmentValues().scenePhase))
}
