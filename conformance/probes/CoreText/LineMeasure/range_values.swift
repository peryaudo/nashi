// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_range_values(_ r: Recorder) {
    var range = CFRange()
    r.record("default", [range.location, range.length])
    range.location = 7
    range.length = 3
    r.record("mutated", [range.location, range.length])
    let pair = CFRange(location: 4, length: 0)
    r.record("pair", [pair.location, pair.length])
    let other = CFRangeMake(-2, 5)
    r.record("made", [other.location, other.length])
}
