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

func probe_UIKit_UIColor_dynamic_equality_distinct_providers(_ r: Recorder) {
    var firstCalls: [Int] = []
    var secondCalls: [Int] = []
    let a = UIColor(dynamicProvider: { traits in
        firstCalls.append(traits.userInterfaceStyle.rawValue)
        return traits.userInterfaceStyle == .dark ? .blue : .red
    })
    let b = UIColor(dynamicProvider: { traits in
        secondCalls.append(traits.userInterfaceStyle.rawValue)
        return traits.userInterfaceStyle == .dark ? .blue : .red
    })
    firstCalls.removeAll()
    secondCalls.removeAll()
    compare(r, "sameResults", a, b)
    r.record("firstCalls", firstCalls)
    r.record("secondCalls", secondCalls)
}
