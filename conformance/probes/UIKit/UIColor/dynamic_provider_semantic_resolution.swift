// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_dynamic_provider_semantic_resolution(_ r: Recorder) {
    let semantic = UIColor.label
    let styles: [UIUserInterfaceStyle] = [.light, .dark, .unspecified]
    var calls: [Int] = []
    let outer = UIColor(dynamicProvider: { traits in
        calls.append(styles.firstIndex(of: traits.userInterfaceStyle) ?? -1)
        return semantic
    })
    func recordColor(_ color: UIColor, _ key: String) {
        let quartz = color.cgColor
        r.record(key + ".space", quartz.colorSpace?.name as String?)
        r.record(key + ".components", quartz.components?.map { Double($0) })
        r.record(key + ".identity", color === semantic)
    }
    r.record("initialCalls", calls)
    for (step, styleIndex) in [0, 1, 0].enumerated() {
        let key = "step." + String(step)
        let traits = UITraitCollection(userInterfaceStyle: styles[styleIndex])
        let result = outer.resolvedColor(with: traits)
        r.record(key + ".calls", calls)
        r.record(key + ".count", calls.count)
        recordColor(result, key + ".result")
        r.record(key + ".callsAfterQuartz", calls)
        recordColor(result.resolvedColor(with: traits), key + ".explicitAgain")
        recordColor(semantic.resolvedColor(with: traits), key + ".direct")
        r.record(key + ".callsAfterExplicitAgain", calls)
    }
}
