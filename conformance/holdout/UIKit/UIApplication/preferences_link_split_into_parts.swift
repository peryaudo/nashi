// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_preferences_link_split_into_parts(_ r: Recorder) {
    let parts = URLComponents(string: UIApplication.openSettingsURLString)
    r.record("parsed", parts != nil)
    r.record("scheme", parts?.scheme)
    r.record("path", parts?.path)
}
