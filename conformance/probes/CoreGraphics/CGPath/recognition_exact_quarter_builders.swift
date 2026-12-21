// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_recognition_exact_quarter_builders(_ r: Recorder) {
    let rect = CGRect(x: 10, y: 20, width: 30, height: 40)
    var rotation = CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 0, ty: 0)
    let initialized = CGPath(rect: rect, transform: &rotation)
    let mutable = CGMutablePath()
    mutable.addRect(rect, transform: rotation)

    let original = CGPath(rect: rect, transform: nil)
    guard let copied = original.mutableCopy(using: &rotation) else {
        r.record("copyExists", false)
        return
    }
    r.record("copyExists", true)
    let plain = CGPath(rect: CGRect(x: -60, y: 10, width: 40, height: 30), transform: nil)

    let hand = CGMutablePath()
    hand.move(to: CGPoint(x: -20, y: 10))
    hand.addLine(to: CGPoint(x: -20, y: 40))
    hand.addLine(to: CGPoint(x: -60, y: 40))
    hand.addLine(to: CGPoint(x: -60, y: 10))
    hand.closeSubpath()

    for (key, path) in [("initializer", initialized), ("mutable", mutable as CGPath)] {
        var output = CGRect(x: 1, y: 2, width: 3, height: 4)
        r.record(key + "Recognized", path.isRect(&output))
        r.record(key + "Output", [Double(output.origin.x), Double(output.origin.y), Double(output.size.width), Double(output.size.height)])
        r.record(key + "EqualPlain", path == plain)
        r.record(key + "EqualCopy", path == copied)
        r.record(key + "EqualHand", path == hand)
    }
    r.record("buildersEqual", initialized == mutable)
    r.record("buildersHashAgree", initialized == mutable ? initialized.hashValue == mutable.hashValue : true)
}
