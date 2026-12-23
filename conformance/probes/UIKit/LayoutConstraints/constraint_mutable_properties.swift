// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_constraint_mutable_properties(_ r: Recorder) {
    let view = UIView()
    let c = view.widthAnchor.constraint(equalToConstant: 10)
    c.identifier = "probe-width"
    c.shouldBeArchived = true
    c.constant = -4.25
    c.priority = UILayoutPriority(321)
    r.record("identifier", c.identifier)
    r.record("shouldBeArchived", c.shouldBeArchived)
    r.record("constant", Double(c.constant))
    r.record("priority", Double(c.priority.rawValue))
    r.record("active", c.isActive)
    c.priority = .required
    r.record("backToRequired", Double(c.priority.rawValue))
    c.identifier = nil
    r.record("identifierCleared", c.identifier)
}
