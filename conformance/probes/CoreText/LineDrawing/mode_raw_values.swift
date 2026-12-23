// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_mode_raw_values(_ r: Recorder) {
    let modes: [CGTextDrawingMode] = [.fill, .stroke, .fillStroke, .invisible, .fillClip, .strokeClip, .fillStrokeClip, .clip]
    r.record("raw", modes.map { Int($0.rawValue) })
}
