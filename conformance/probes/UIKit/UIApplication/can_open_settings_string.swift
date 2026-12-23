// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_can_open_settings_string(_ r: Recorder) {
    let url = URL(string: UIApplication.openSettingsURLString)!
    r.record("canOpen", UIApplication.shared.canOpenURL(url))
}
