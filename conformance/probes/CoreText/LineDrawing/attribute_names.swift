// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_attribute_names(_ r: Recorder) {
    r.record("color", kCTForegroundColorAttributeName as String)
    r.record("fromContext", kCTForegroundColorFromContextAttributeName as String)
}
