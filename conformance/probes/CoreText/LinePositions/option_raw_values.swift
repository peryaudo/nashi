// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_option_raw_values(_ r: Recorder) {
    let options: [CTLineBoundsOptions] = [.excludeTypographicLeading, .excludeTypographicShifts, .useHangingPunctuation, .useGlyphPathBounds, .useOpticalBounds, .includeLanguageExtents]
    let union = options.reduce(into: CTLineBoundsOptions()) { $0.formUnion($1) }
    r.record("each", options.map { $0.rawValue })
    r.record("union", union.rawValue)
    r.record("emptyLiteral", ([] as CTLineBoundsOptions).rawValue)
    r.record("initializer", CTLineBoundsOptions().rawValue)
    r.record("zero", CTLineBoundsOptions(rawValue: 0).rawValue)
}
