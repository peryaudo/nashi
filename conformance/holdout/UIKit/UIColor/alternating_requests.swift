// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_alternating_requests(_ r: Recorder) {
    let light = UIColor(white: 0.8, alpha: 0.45)
    let dark = UIColor(red: 0.1, green: 0.25, blue: 0.5, alpha: 0.65)
    let unspecified = UIColor(white: 0.3, alpha: 0.2)
    let styles: [UIUserInterfaceStyle] = [.dark, .light, .unspecified]
    var calls: [Int] = []
    let dynamic = UIColor(dynamicProvider: { traits in
        let index = styles.firstIndex(of: traits.userInterfaceStyle) ?? -1
        calls.append(index)
        if index == 0 { return dark }
        if index == 1 { return light }
        return unspecified
    })
    r.record("initialCalls", calls)
    for (step, index) in [0, 0, 1, 2, 0].enumerated() {
        let resolved = dynamic.resolvedColor(with: UITraitCollection(userInterfaceStyle: styles[index]))
        let key = "step." + String(step)
        r.record(key + ".calls", calls)
        r.record(key + ".count", calls.count)
        r.record(key + ".components", resolved.cgColor.components?.map { Double($0) })
        r.record(key + ".identity", [resolved === dark, resolved === light, resolved === unspecified])
    }
}
