// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_tap_touch_required_counts(_ r: Recorder) {
    let g = UITapGestureRecognizer()
    for count in [2, 0, -1, 1] {
        g.numberOfTouchesRequired = count
        r.record("touches_" + String(count), g.numberOfTouchesRequired)
    }
}
