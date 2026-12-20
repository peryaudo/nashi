// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func compare(_ r: Recorder, _ key: String, _ a: UIColor, _ b: UIColor) {
    r.record(key + ".identity", a === b)
    r.record(key + ".isEqual", [a.isEqual(b), b.isEqual(a)])
    r.record(key + ".operators", [a == b, b == a, a != b, b != a])
    r.record(key + ".hashEqual", a.hash == b.hash)
    r.record(key + ".setCount", Set([a, b]).count)
}

func probe_UIKit_UIColor_dynamic_equality_resolved(_ r: Recorder) {
    var calls: [Int] = []
    let color = UIColor(dynamicProvider: { traits in
        calls.append(traits.userInterfaceStyle.rawValue)
        return UIColor(white: 0.6, alpha: 1)
    })
    let traits = UITraitCollection(userInterfaceStyle: .light)
    let first = color.resolvedColor(with: traits)
    let second = color.resolvedColor(with: traits)
    calls.removeAll()
    compare(r, "dynamicAndResolved", color, first)
    compare(r, "resolvedPair", first, second)
    r.record("calls", calls)
}
