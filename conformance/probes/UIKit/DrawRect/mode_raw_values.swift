// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_mode_raw_values(_ r: Recorder) {
    let values: [UIView.ContentMode] = [.scaleToFill, .scaleAspectFit, .scaleAspectFill, .redraw, .center, .top, .bottom, .left, .right, .topLeft, .topRight, .bottomLeft, .bottomRight]
    r.record("values", values.map { $0.rawValue })
    r.record("roundTrip", values.map { UIView.ContentMode(rawValue: $0.rawValue) == $0 })
}
