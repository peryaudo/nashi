// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

private final class ProbeUIColorSubclass: UIColor, @unchecked Sendable {
    override func withAlphaComponent(_ alpha: CGFloat) -> UIColor {
        super.withAlphaComponent(alpha)
    }
}

func probe_UIKit_UIColor_subclass_alpha_override(_ r: Recorder) {
    let color = ProbeUIColorSubclass(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7)
    let changed = color.withAlphaComponent(0.3)
    r.record("components", changed.cgColor.components?.map { Double($0) })
}
