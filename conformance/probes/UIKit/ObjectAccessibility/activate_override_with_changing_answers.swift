// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class EveryThirdRecognizer: UITapGestureRecognizer {
    var calls = 0
    override func accessibilityActivate() -> Bool {
        calls += 1
        return calls % 3 == 0
    }
}

@MainActor
func probe_UIKit_ObjectAccessibility_activate_override_with_changing_answers(_ r: Recorder) {
    let recognizer = EveryThirdRecognizer(target: nil, action: nil)
    let base: NSObject = recognizer
    var answers: [Bool] = []
    for _ in 0..<5 {
        answers.append(base.accessibilityActivate())
    }
    r.record("answers", answers)
    r.record("calls", recognizer.calls)
    r.record("freshRecognizer", UIGestureRecognizer(target: nil, action: nil).accessibilityActivate())
    r.record("freshNavigationItem", UINavigationItem(title: "Queue").accessibilityActivate())
}
