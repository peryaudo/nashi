// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_revisit_after_switching(_ r: Recorder) {
    let colors: [UIColor] = [.systemMint, .systemGray5, .secondaryLabel,
                             .opaqueSeparator, .tertiarySystemBackground, .quaternarySystemFill]
    let styles: [UIUserInterfaceStyle] = [.dark, .light, .unspecified, .dark]
    for (step, style) in styles.enumerated() {
        let traits = UITraitCollection(userInterfaceStyle: style)
        for (index, color) in colors.enumerated() {
            let resolved = color.resolvedColor(with: traits)
            let quartz = resolved.cgColor
            var red: CGFloat = 11
            var green: CGFloat = 12
            var blue: CGFloat = 13
            var alpha: CGFloat = 14
            let success = resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            let key = String(step) + "." + String(index)
            r.record(key + ".success", success)
            r.record(key + ".rgba", [red, green, blue, alpha].map { Double($0) })
            r.record(key + ".space", quartz.colorSpace?.name as String?)
            r.record(key + ".components", quartz.components?.map { Double($0) })
        }
    }
}
