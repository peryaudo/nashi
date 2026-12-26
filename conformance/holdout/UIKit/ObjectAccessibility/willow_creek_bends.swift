// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class CountingLayer: CALayer {
    var calls = 0
    override func accessibilityActivate() -> Bool {
        calls += 1
        return calls % 2 == 1
    }
}

@MainActor
func probe_UIKit_ObjectAccessibility_willow_creek_bends(_ r: Recorder) {
    let counter = CountingLayer()
    let base: NSObject = counter
    var answers: [Bool] = []
    for _ in 0..<4 {
        answers.append(base.accessibilityActivate())
    }
    r.record("answers", answers)
    r.record("calls", counter.calls)
    r.record("untouchedLayer", CALayer().accessibilityActivate())
    r.record("untouchedController", UIViewController().accessibilityActivate())
}
