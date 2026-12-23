// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_maple_ferry_twin_shades(_ r: Recorder) {
    func make(_ height: CGFloat, _ blur: CGFloat, _ color: UIColor) -> NSShadow {
        let value = NSShadow()
        value.shadowOffset = CGSize(width: -1, height: height)
        value.shadowBlurRadius = blur
        value.shadowColor = color
        return value
    }
    let base = make(2, 4, .purple)
    r.record("same", base == make(2, 4, .purple))
    r.record("sameHash", base.hash == make(2, 4, .purple).hash)
    r.record("height", base == make(3, 4, .purple))
    r.record("blur", base == make(2, 5, .purple))
    r.record("color", base == make(2, 4, .brown))
}
