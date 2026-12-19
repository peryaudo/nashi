// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_ownership_transfer_between_containers(_ r: Recorder) {
    let a = UIView()
    let b = UIView()
    let g = UIGestureRecognizer()
    r.record("initial", a.gestureRecognizers?.count)
    a.addGestureRecognizer(g)
    r.record("added", a.gestureRecognizers?.count)
    r.record("owner", g.view === a)
    a.addGestureRecognizer(g)
    r.record("duplicate", a.gestureRecognizers?.count)
    b.addGestureRecognizer(g)
    r.record("old", a.gestureRecognizers?.count)
    r.record("new", b.gestureRecognizers?.count)
    r.record("moved", g.view === b)
    b.removeGestureRecognizer(g)
    r.record("removed", b.gestureRecognizers?.count)
    r.record("detached", g.view == nil)
}
