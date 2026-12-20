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

func probe_UIKit_UIColor_dynamic_equality_different_providers(_ r: Recorder) {
    var calls: [[Int]] = [[], [], []]
    let a = UIColor(dynamicProvider: { traits in
        calls[0].append(traits.userInterfaceStyle.rawValue)
        return traits.userInterfaceStyle == .dark ? .blue : .red
    })
    let darkDiffers = UIColor(dynamicProvider: { traits in
        calls[1].append(traits.userInterfaceStyle.rawValue)
        return traits.userInterfaceStyle == .dark ? .green : .red
    })
    let lightDiffers = UIColor(dynamicProvider: { traits in
        calls[2].append(traits.userInterfaceStyle.rawValue)
        return traits.userInterfaceStyle == .light ? .green : (traits.userInterfaceStyle == .dark ? .blue : .red)
    })
    calls = [[], [], []]
    compare(r, "darkDiffers", a, darkDiffers)
    compare(r, "lightDiffers", a, lightDiffers)
    r.record("calls", calls)
}
