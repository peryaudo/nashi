// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_raw_values_deprecated_keys(_ r: Recorder) {
    r.record("expansion", NSAttributedString.Key.expansion.rawValue)
    r.record("obliqueness", NSAttributedString.Key.obliqueness.rawValue)
    r.record("verticalGlyphForm", NSAttributedString.Key.verticalGlyphForm.rawValue)
}
