// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_font_attribute_key(_ r: Recorder) {
    r.record("key", kCTFontAttributeName as String)
}
