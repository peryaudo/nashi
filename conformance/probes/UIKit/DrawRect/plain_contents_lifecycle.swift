// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_plain_contents_lifecycle(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 0, y: 0, width: 60, height: 40))
    v.layer.displayIfNeeded()
    r.record("initial", v.layer.contents != nil)
    v.setNeedsDisplay()
    v.layer.displayIfNeeded()
    r.record("marked", v.layer.contents != nil)
}
