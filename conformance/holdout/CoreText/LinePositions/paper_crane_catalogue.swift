// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_paper_crane_catalogue(_ r: Recorder) {
    var mixed: CTLineBoundsOptions = [.useOpticalBounds, .excludeTypographicShifts]
    r.record("pair", mixed.rawValue)
    mixed.remove(.useOpticalBounds)
    r.record("left", mixed.rawValue)
    r.record("same", mixed == CTLineBoundsOptions(rawValue: mixed.rawValue))
    r.record("kept", CTLineBoundsOptions(rawValue: 1 << 30).union(.useHangingPunctuation).rawValue)
}
