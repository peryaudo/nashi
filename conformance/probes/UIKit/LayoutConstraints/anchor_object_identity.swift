// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_anchor_object_identity(_ r: Recorder) {
    let view = UIView()
    let other = UIView()
    r.record("top", [view.topAnchor === view.topAnchor, view.topAnchor.isEqual(view.topAnchor)])
    r.record("width", [view.widthAnchor === view.widthAnchor, view.widthAnchor.isEqual(view.widthAnchor)])
    r.record("left", [view.leftAnchor === view.leftAnchor, view.leftAnchor.isEqual(view.leftAnchor)])
    r.record("differentAttribute", view.leftAnchor.isEqual(view.leadingAnchor))
    r.record("differentView", view.topAnchor.isEqual(other.topAnchor))
    let first = view.topAnchor
    let second = view.topAnchor
    r.record("retained", [first === second, first.isEqual(second), first.hash == second.hash])
}
