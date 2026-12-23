// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_string_equality_with_equal_shadows(_ r: Recorder) {
    func make(_ blur: CGFloat) -> NSAttributedString {
        let shadow = NSShadow()
        shadow.shadowBlurRadius = blur
        return NSAttributedString(string: "ab", attributes: [.shadow: shadow])
    }
    r.record("equal", make(2).isEqual(to: make(2)))
    r.record("different", make(2).isEqual(to: make(3)))
}
