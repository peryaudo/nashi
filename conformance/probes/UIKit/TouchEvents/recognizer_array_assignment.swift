// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_recognizer_array_assignment(_ r: Recorder) {
    let a = UIView()
    let b = UIView()
    let first = UITapGestureRecognizer()
    let second = UITapGestureRecognizer()
    b.addGestureRecognizer(second)
    a.gestureRecognizers = [first, second]
    r.record("count", a.gestureRecognizers?.count)
    r.record("order", a.gestureRecognizers?.first === first)
    r.record("owners", [first.view === a, second.view === a])
    r.record("oldCount", b.gestureRecognizers?.count)
    a.gestureRecognizers = [second]
    r.record("firstDetached", first.view == nil)
    a.gestureRecognizers = nil
    r.record("cleared", a.gestureRecognizers?.count)
    r.record("secondDetached", second.view == nil)
}
