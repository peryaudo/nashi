// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_planks_across_ditch(_ r: Recorder) {
    let inputs: [(String, [CGFloat])] = [
        ("kCGColorSpaceExtendedLinearSRGB", [-0.18, 0.61, 1.25, 0.41]),
        ("kCGColorSpaceExtendedLinearGray", [1.25, 0.41])
    ]
    for (spaceName, components) in inputs {
        let space = CGColorSpace(name: spaceName as CFString)!
        let base = CGColor(colorSpace: space, components: components)!
        let alphas: [CGFloat] = [0.41, -0.75, 1.25]
        for (index, alpha) in alphas.enumerated() {
            let source = base.copy(alpha: alpha)!
            let color = UIColor(cgColor: source)
            let quartz = color.cgColor
            let key = spaceName + "." + String(index)
            r.record(key + ".space", quartz.colorSpace?.name as String?)
            r.record(key + ".components", quartz.components?.map { Double($0) })
            r.record(key + ".bits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".alpha", Double(quartz.alpha))
            r.record(key + ".equal", source == quartz)
            let replacements: [CGFloat] = [alpha, 0.61, -0.125, 1.9]
            for (replacementIndex, replacement) in replacements.enumerated() {
                let changed = color.withAlphaComponent(replacement)
                let changedQuartz = changed.cgColor
                let changedKey = key + ".replacement." + String(replacementIndex)
                r.record(changedKey + ".space", changedQuartz.colorSpace?.name as String?)
                r.record(changedKey + ".bits", changedQuartz.components?.map { String(Double($0).bitPattern, radix: 16) })
                r.record(changedKey + ".alpha", Double(changedQuartz.alpha))
                r.record(changedKey + ".equal", color.isEqual(changed))
            }
        }
    }
}
