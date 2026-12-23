// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_applying_nil_argument(_ r: Recorder) {
    let c = UIImage.SymbolConfiguration(pointSize: 23)
    let result = c.applying(nil)
    r.record("identical", result === c)
    r.record("equal", result == c)
}
