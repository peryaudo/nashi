// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_semantic_background_resolution(_ r: Recorder) {
    let colors: [(String, UIColor)] = [
        ("systemBackground", .systemBackground),
        ("secondarySystemBackground", .secondarySystemBackground),
        ("tertiarySystemBackground", .tertiarySystemBackground),
        ("systemGroupedBackground", .systemGroupedBackground),
        ("secondarySystemGroupedBackground", .secondarySystemGroupedBackground),
        ("tertiarySystemGroupedBackground", .tertiarySystemGroupedBackground),
        ("groupTableViewBackground", .groupTableViewBackground)
    ]
    let styles: [(String, UIUserInterfaceStyle)] = [
        ("light", .light), ("dark", .dark), ("unspecified", .unspecified)
    ]
    for (styleName, style) in styles {
        let traits = UITraitCollection(userInterfaceStyle: style)
        for (name, color) in colors {
            let resolved = color.resolvedColor(with: traits)
            let quartz = resolved.cgColor
            var red: CGFloat = 11
            var green: CGFloat = 12
            var blue: CGFloat = 13
            var alpha: CGFloat = 14
            let success = resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            let key = name + "." + styleName
            r.record(key + ".success", success)
            r.record(key + ".rgba", [red, green, blue, alpha].map { Double($0) })
            r.record(key + ".rgbaBits", [red, green, blue, alpha].map { String(Double($0).bitPattern, radix: 16) })
            r.record(key + ".space", quartz.colorSpace?.name as String?)
            r.record(key + ".components", quartz.components?.map { Double($0) })
            r.record(key + ".componentBits", quartz.components?.map { String(Double($0).bitPattern, radix: 16) })
        }
    }
}
