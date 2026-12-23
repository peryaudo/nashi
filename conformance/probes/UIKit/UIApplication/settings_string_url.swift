// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_settings_string_url(_ r: Recorder) {
    let url = URL(string: UIApplication.openSettingsURLString)
    r.record("accepted", url != nil)
    r.record("scheme", url?.scheme)
    r.record("absolute", url?.absoluteString)
}
