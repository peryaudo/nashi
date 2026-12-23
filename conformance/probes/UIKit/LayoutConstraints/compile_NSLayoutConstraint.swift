// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_compile_NSLayoutConstraint(_ r: Recorder) {
    _ = { (a: UIView, b: UIView?) -> NSLayoutConstraint in
        NSLayoutConstraint(item: a, attribute: .left, relatedBy: .equal, toItem: b, attribute: .left, multiplier: 1, constant: 0)
    }
    _ = { (format: String, metrics: [String: Any]?, views: [String: Any]) -> [NSLayoutConstraint] in
        NSLayoutConstraint.constraints(withVisualFormat: format, metrics: metrics, views: views)
    }
    _ = { (format: String, views: [String: Any]) -> [NSLayoutConstraint] in
        NSLayoutConstraint.constraints(withVisualFormat: format, options: [.alignAllTop], metrics: nil, views: views)
    }
    _ = { (c: NSLayoutConstraint, list: [NSLayoutConstraint]) in
        c.isActive = !c.isActive
        NSLayoutConstraint.activate(list)
        NSLayoutConstraint.deactivate(list)
        let _: AnyObject? = c.firstItem
        let _: NSLayoutConstraint.Attribute = c.firstAttribute
        let _: NSLayoutConstraint.Relation = c.relation
        let _: AnyObject? = c.secondItem
        let _: NSLayoutConstraint.Attribute = c.secondAttribute
        let _: CGFloat = c.multiplier
        c.constant = c.constant + 1
        let _: NSLayoutAnchor<AnyObject> = c.firstAnchor
        let _: NSLayoutAnchor<AnyObject>? = c.secondAnchor
        c.priority = .defaultHigh
        c.identifier = c.identifier
        c.shouldBeArchived = c.shouldBeArchived
    }
    r.record("compiled", true)
}
