// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

@MainActor
func probe_SwiftUI_Gradients_lynx_under_aspen(_ r: Recorder) {
    let first = paint(0.3, 0.6, 0.9)
    let second = paint(0.9, 0.6, 0.3)
    let pointA = UnitPoint(x: -1, y: 2)
    let pointB = UnitPoint(x: -1, y: 2)
    let pointC = UnitPoint(x: 2, y: -1)
    r.record("points", [pointA == pointB, pointA == pointC])
    r.record("pointHashes", pointA.hashValue == pointB.hashValue)
    let a = Gradient.Stop(color: first, location: 0.6)
    let b = Gradient.Stop(color: second, location: 0.4)
    r.record("stops", [a == Gradient.Stop(color: first, location: 0.6), a == b,
                       a == Gradient.Stop(color: second, location: 0.6),
                       a == Gradient.Stop(color: first, location: 0.4)])
    r.record("stopHashes", a.hashValue == Gradient.Stop(color: first, location: 0.6).hashValue)
    let ordered = Gradient(stops: [a, b])
    r.record("sameOrder", ordered == Gradient(stops: [a, b]))
    r.record("sameOrderHashes", ordered.hashValue == Gradient(stops: [a, b]).hashValue)
    r.record("otherOrder", ordered == Gradient(stops: [b, a]))
    r.record("colorsAgainstStops", Gradient(colors: [first, second]) == Gradient(stops: [
        Gradient.Stop(color: first, location: 0), Gradient.Stop(color: second, location: 1)
    ]))
    r.record("oneColorAgainstTwo", Gradient(colors: [first]) == Gradient(colors: [first, first]))
    r.record("clampedAgainstOutside", Gradient(stops: [Gradient.Stop(color: first, location: -1)])
        == Gradient(stops: [Gradient.Stop(color: first, location: 0)]))
}
