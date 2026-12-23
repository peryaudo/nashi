// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_settings_string_text(_ r: Recorder) {
    r.record("text", UIApplication.openSettingsURLString)
}
