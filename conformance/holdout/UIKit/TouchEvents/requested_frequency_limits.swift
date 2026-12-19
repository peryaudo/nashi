// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_requested_frequency_limits(_ r: Recorder) {
    let g = UITapGestureRecognizer()
    for count in [3, -2, 0, 1] {
        g.numberOfTapsRequired = count
        r.record("taps_" + String(count), g.numberOfTapsRequired)
    }
}
