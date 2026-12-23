// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_time_without_task(_ r: Recorder) {
    let remaining = UIApplication.shared.backgroundTimeRemaining
    r.record("finite", remaining.isFinite)
    r.record("greatest", remaining == Double.greatestFiniteMagnitude)
}
