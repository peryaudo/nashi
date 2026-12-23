// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_translates_and_requires_defaults(_ r: Recorder) {
    let view = UIView()
    let framed = UIView(frame: CGRect(x: 1, y: 2, width: 3, height: 4))
    r.record("translates", [view.translatesAutoresizingMaskIntoConstraints, framed.translatesAutoresizingMaskIntoConstraints])
    r.record("requires", UIView.requiresConstraintBasedLayout)
    view.translatesAutoresizingMaskIntoConstraints = false
    r.record("changed", view.translatesAutoresizingMaskIntoConstraints)
}
