// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_fixed_resolution_identity(_ r: Recorder) {
    let colors = [UIColor(red: 0.15, green: 0.45, blue: 0.75, alpha: 0.55),
                  UIColor(white: 0.25, alpha: 0.6), UIColor.red]
    let styles: [UIUserInterfaceStyle] = [.light, .dark, .unspecified]
    for (colorIndex, color) in colors.enumerated() {
        for (styleIndex, style) in styles.enumerated() {
            let resolved = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
            let key = String(colorIndex) + "." + String(styleIndex)
            r.record(key + ".identity", resolved === color)
            r.record(key + ".components", resolved.cgColor.components?.map { Double($0) })
        }
    }
}
