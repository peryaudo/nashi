// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_recognition_exact_half_turn_copy(_ r: Recorder) {
    let rect = CGRect(x: 10, y: 20, width: 30, height: 40)
    let original = CGPath(rect: rect, transform: nil)
    var transform = CGAffineTransform(a: -1, b: 0, c: 0, d: -1, tx: 0, ty: 0)
    guard let path = original.mutableCopy(using: &transform) else {
        r.record("exists", false)
        return
    }
    r.record("exists", true)
    let built = CGPath(rect: rect, transform: &transform)
    let plain = CGPath(rect: CGRect(x: -40, y: -60, width: 30, height: 40), transform: nil)
    let hand = CGMutablePath()
    hand.move(to: CGPoint(x: -10, y: -20))
    hand.addLine(to: CGPoint(x: -40, y: -20))
    hand.addLine(to: CGPoint(x: -40, y: -60))
    hand.addLine(to: CGPoint(x: -10, y: -60))
    hand.closeSubpath()
    var output = CGRect(x: 1, y: 2, width: 3, height: 4)
    r.record("recognized", path.isRect(&output))
    r.record("output", [Double(output.origin.x), Double(output.origin.y), Double(output.size.width), Double(output.size.height)])
    r.record("equalBuilder", path == built)
    r.record("equalPlain", path == plain)
    r.record("equalHand", path == hand)
}
