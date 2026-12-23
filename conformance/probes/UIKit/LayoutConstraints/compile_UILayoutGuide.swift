// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_compile_UILayoutGuide(_ r: Recorder) {
    _ = { (g: UILayoutGuide, view: UIView?) in
        g.identifier = g.identifier
        let _: CGRect = g.layoutFrame
        g.owningView = view
        let _: [NSLayoutYAxisAnchor] = [g.topAnchor, g.bottomAnchor, g.centerYAnchor]
        let _: [NSLayoutXAxisAnchor] = [g.leftAnchor, g.rightAnchor, g.leadingAnchor, g.trailingAnchor, g.centerXAnchor]
        let _: [NSLayoutDimension] = [g.widthAnchor, g.heightAnchor]
        let _: Bool = g.hasAmbiguousLayout
        let _: [NSLayoutConstraint] = g.constraintsAffectingLayout(for: .horizontal)
    }
    _ = { (coder: NSCoder) -> UILayoutGuide? in UILayoutGuide(coder: coder) }
    r.record("compiled", true)
}
