// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_task_end_invalid(_ r: Recorder) {
    UIApplication.shared.endBackgroundTask(.invalid)
    r.record("returned", true)
}
