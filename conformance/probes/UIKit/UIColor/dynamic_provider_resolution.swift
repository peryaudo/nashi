// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_dynamic_provider_resolution(_ r: Recorder) {
    let light = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.8)
    let dark = UIColor(red: 0.7, green: 0.3, blue: 0.1, alpha: 0.5)
    let unspecified = UIColor(white: 0.35, alpha: 0.9)
    let styles: [UIUserInterfaceStyle] = [.light, .dark, .unspecified]
    var calls: [Int] = []
    let dynamic = UIColor(dynamicProvider: { traits in
        let index = styles.firstIndex(of: traits.userInterfaceStyle) ?? -1
        calls.append(index)
        if index == 0 { return light }
        if index == 1 { return dark }
        return unspecified
    })
    r.record("initialCalls", calls)
    for (step, index) in [0, 1, 0, 2, 1].enumerated() {
        let resolved = dynamic.resolvedColor(with: UITraitCollection(userInterfaceStyle: styles[index]))
        let key = "step." + String(step)
        r.record(key + ".calls", calls)
        r.record(key + ".count", calls.count)
        r.record(key + ".components", resolved.cgColor.components?.map { Double($0) })
        r.record(key + ".identity", [resolved === light, resolved === dark, resolved === unspecified])
    }
}
