// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_tap_required_counts(_ r: Recorder) {
    let g = UITapGestureRecognizer()
    for count in [2, 0, -1, 1] {
        g.numberOfTapsRequired = count
        r.record("taps_" + String(count), g.numberOfTapsRequired)
    }
}
