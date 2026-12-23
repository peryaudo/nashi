// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_raw_values_rendering_keys(_ r: Recorder) {
    r.record("font", NSAttributedString.Key.font.rawValue)
    r.record("backgroundColor", NSAttributedString.Key.backgroundColor.rawValue)
    r.record("baselineOffset", NSAttributedString.Key.baselineOffset.rawValue)
    r.record("foregroundColor", NSAttributedString.Key.foregroundColor.rawValue)
    r.record("kern", NSAttributedString.Key.kern.rawValue)
    r.record("ligature", NSAttributedString.Key.ligature.rawValue)
    r.record("paragraphStyle", NSAttributedString.Key.paragraphStyle.rawValue)
    r.record("strikethroughColor", NSAttributedString.Key.strikethroughColor.rawValue)
    r.record("strikethroughStyle", NSAttributedString.Key.strikethroughStyle.rawValue)
    r.record("strokeColor", NSAttributedString.Key.strokeColor.rawValue)
    r.record("strokeWidth", NSAttributedString.Key.strokeWidth.rawValue)
    r.record("tracking", NSAttributedString.Key.tracking.rawValue)
    r.record("underlineColor", NSAttributedString.Key.underlineColor.rawValue)
    r.record("underlineStyle", NSAttributedString.Key.underlineStyle.rawValue)
    r.record("writingDirection", NSAttributedString.Key.writingDirection.rawValue)
}
