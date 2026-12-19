// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_granite_meadow_flags(_ r: Recorder) {
    let before = CGGradientDrawingOptions.drawsBeforeStartLocation
    let after = CGGradientDrawingOptions.drawsAfterEndLocation
    let empty: CGGradientDrawingOptions = []
    r.record("before", before.rawValue)
    r.record("after", after.rawValue)
    r.record("empty", empty.rawValue)
    r.record("union", before.union(after).rawValue)
    r.record("unknown", CGGradientDrawingOptions(rawValue: UInt32.max - 3).rawValue)
}
