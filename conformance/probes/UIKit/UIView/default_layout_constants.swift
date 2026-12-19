// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIView_default_layout_constants(_ r: Recorder) {
    let view = UIView()
    r.record("detached", view.superview == nil && view.window == nil)
    r.record("requiresConstraintBasedLayout", type(of: view).requiresConstraintBasedLayout)
    let compressed = UIView.layoutFittingCompressedSize
    let expanded = UIView.layoutFittingExpandedSize
    r.record("compressed", [Double(compressed.width), Double(compressed.height)])
    r.record("expanded", [Double(expanded.width), Double(expanded.height)])
    r.record("noIntrinsicMetric", Double(UIView.noIntrinsicMetric))
}
