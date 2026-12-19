// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_fill_without_context(_ r: Recorder) {
    UIBezierPath(rect: CGRect(x: 10, y: 20, width: 30, height: 40)).fill()
    r.record("returned", true)
}
