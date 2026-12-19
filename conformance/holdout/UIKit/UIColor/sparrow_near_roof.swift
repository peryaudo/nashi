// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_sparrow_near_roof(_ r: Recorder) {
    let original = UIColor(white: 0.63, alpha: 0.24)
    let changed = original.withAlphaComponent(0.24)
    r.record("identical", changed === original)
    r.record("equal", changed == original)
}
