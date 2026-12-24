// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_EnvironmentActions_motion_default_value(_ r: Recorder) {
    r.record("reduceMotion", EnvironmentValues().accessibilityReduceMotion)
}
