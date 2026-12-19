// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_insets_defaults(_ r: Recorder) {
    r.record("init", [UIEdgeInsets().top, UIEdgeInsets().left, UIEdgeInsets().bottom, UIEdgeInsets().right].map(Double.init), as: .geometry)
    r.record("zero", [UIEdgeInsets.zero.top, UIEdgeInsets.zero.left, UIEdgeInsets.zero.bottom, UIEdgeInsets.zero.right].map(Double.init), as: .geometry)
}
