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

func probe_UIKit_UIColor_dynamic_equality_fixed(_ r: Recorder) {
    let fixed = UIColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 1)
    var calls: [[Int]] = [[], []]
    let constant = UIColor(dynamicProvider: { traits in
        calls[0].append(traits.userInterfaceStyle.rawValue)
        return fixed
    })
    let varying = UIColor(dynamicProvider: { traits in
        calls[1].append(traits.userInterfaceStyle.rawValue)
        return traits.userInterfaceStyle == .dark ? .black : fixed
    })
    calls = [[], []]
    _ = varying.cgColor
    r.record("standingStyles", calls[1])
    calls = [[], []]
    compare(r, "constant", constant, fixed)
    compare(r, "varying", varying, fixed)
    r.record("calls", calls)
}
