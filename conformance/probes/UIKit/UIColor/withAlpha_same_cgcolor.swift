// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_withAlpha_same_cgcolor(_ r: Recorder) {
    let original = UIColor(cgColor: CGColor(srgbRed: 0.2, green: 0.4, blue: 0.6, alpha: 0.7))
    let changed = original.withAlphaComponent(0.7)
    r.record("identical", changed === original)
    r.record("equal", changed == original)
}
