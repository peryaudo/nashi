// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_withAlpha_same_gray(_ r: Recorder) {
    let original = UIColor(white: 0.3, alpha: 0.7)
    let changed = original.withAlphaComponent(0.7)
    r.record("identical", changed === original)
    r.record("equal", changed == original)
}
