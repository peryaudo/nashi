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

func probe_UIKit_UIColor_paired_mosaic_fragments(_ r: Recorder) {
    var calls: [Int] = []
    let provider: (UITraitCollection) -> UIColor = { traits in
        calls.append(traits.userInterfaceStyle.rawValue)
        return traits.userInterfaceStyle == .dark ? .purple : .orange
    }
    let first = UIColor(dynamicProvider: provider)
    let second = UIColor(dynamicProvider: provider)
    calls.removeAll()
    compare(r, "pair", first, second)
    r.record("calls", calls)
}
