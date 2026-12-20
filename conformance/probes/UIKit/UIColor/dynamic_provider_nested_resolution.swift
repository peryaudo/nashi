// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_dynamic_provider_nested_resolution(_ r: Recorder) {
    let styles: [UIUserInterfaceStyle] = [.light, .dark, .unspecified]
    let light = UIColor(red: 0.15, green: 0.35, blue: 0.65, alpha: 0.85)
    let dark = UIColor(red: 0.75, green: 0.25, blue: 0.45, alpha: 0.55)
    let unspecified = UIColor(white: 0.4, alpha: 0.9)
    var outerCalls: [Int] = []
    var innerCalls: [Int] = []
    let inner = UIColor(dynamicProvider: { traits in
        let index = styles.firstIndex(of: traits.userInterfaceStyle) ?? -1
        innerCalls.append(index)
        if index == 0 { return light }
        if index == 1 { return dark }
        return unspecified
    })
    let outer = UIColor(dynamicProvider: { traits in
        outerCalls.append(styles.firstIndex(of: traits.userInterfaceStyle) ?? -1)
        return inner
    })
    func recordCalls(_ key: String) {
        r.record(key + ".outerStyles", outerCalls)
        r.record(key + ".innerStyles", innerCalls)
        r.record(key + ".outerCount", outerCalls.count)
        r.record(key + ".innerCount", innerCalls.count)
    }
    func recordColor(_ color: UIColor, _ key: String) {
        let quartz = color.cgColor
        r.record(key + ".space", quartz.colorSpace?.name as String?)
        r.record(key + ".components", quartz.components?.map { Double($0) })
        r.record(key + ".identity", [color === inner, color === light,
                                    color === dark, color === unspecified])
    }
    recordCalls("initial")
    for (step, styleIndex) in [0, 1, 0].enumerated() {
        let key = "step." + String(step)
        let traits = UITraitCollection(userInterfaceStyle: styles[styleIndex])
        let result = outer.resolvedColor(with: traits)
        recordCalls(key + ".resolved")
        recordColor(result, key + ".result")
        recordCalls(key + ".quartzRead")
        let resolvedAgain = result.resolvedColor(with: traits)
        recordColor(resolvedAgain, key + ".explicitAgain")
        recordCalls(key + ".explicitAgain")
    }
}
