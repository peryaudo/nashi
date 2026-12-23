// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit


@MainActor
func probe_QuartzCore_CALayer_marked_base_class_layer_flush(_ r: Recorder) {
    let layer = CALayer()
    layer.frame = CGRect(x: 10, y: 10, width: 20, height: 20)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.layer.addSublayer(layer)
    window.isHidden = false
    defer { window.isHidden = true }
    CATransaction.flush()
    ProbeRunLoop.run(for: 0.05)
    CATransaction.flush()
    layer.setNeedsDisplay()
    r.record("markedBeforeFlush", layer.needsDisplay())
    CATransaction.flush()
    r.record("markedAfterFlush", layer.needsDisplay())
    r.record("hasContents", layer.contents != nil)
}
