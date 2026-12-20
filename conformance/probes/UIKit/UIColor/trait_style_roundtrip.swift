// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_UIKit_UIColor_trait_style_roundtrip(_ r: Recorder) {
    let styles: [UIUserInterfaceStyle] = [.unspecified, .light, .dark]
    for (index, style) in styles.enumerated() {
        let traits = UITraitCollection(userInterfaceStyle: style)
        r.record("style.\(index)", styles.map { traits.userInterfaceStyle == $0 })
    }
}
