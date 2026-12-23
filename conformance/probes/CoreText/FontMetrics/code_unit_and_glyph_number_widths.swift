// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_code_unit_and_glyph_number_widths(_ r: Recorder) {
    r.record("codeUnitMax", UniChar.max)
    r.record("glyphMax", CGGlyph.max)
    r.record("indexMax", CGFontIndex.max)
}
