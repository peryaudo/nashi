// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ActivatingModel: NSObject {
    let answer: Bool
    var calls = 0
    init(answer: Bool) { self.answer = answer }
    override func accessibilityActivate() -> Bool {
        calls += 1
        return answer
    }
}

@MainActor
func probe_UIKit_ObjectAccessibility_activate_objects_and_overrides(_ r: Recorder) {
    let plain = NSObject()
    r.record("plainFirst", plain.accessibilityActivate())
    r.record("plainSecond", plain.accessibilityActivate())
    let yes = ActivatingModel(answer: true)
    let no = ActivatingModel(answer: false)
    let base: NSObject = yes
    r.record("yes", base.accessibilityActivate())
    r.record("no", (no as NSObject).accessibilityActivate())
    r.record("yesCalls", yes.calls)
    r.record("noCalls", no.calls)
    r.record("gesture", UITapGestureRecognizer().accessibilityActivate())
    r.record("responder", UIResponder().accessibilityActivate())
}
