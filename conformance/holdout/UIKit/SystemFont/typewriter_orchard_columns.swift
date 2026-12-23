// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_typewriter_orchard_columns(_ r: Recorder) {
    let font = UIFont.monospacedSystemFont(ofSize: 23, weight: .semibold)
    func width(_ string: String) -> CGFloat {
        (string as NSString).size(withAttributes: [.font: font]).width
    }
    r.record("narrowAndWide", abs(width("llllll") - width("mmmmmm")) < 0.001)
    r.record("punctuationAndDigits", abs(width(",;:!|'") - width("314159")) < 0.001)
    r.record("traits", font.fontDescriptor.symbolicTraits.rawValue)
    r.record("pointSize", Double(font.pointSize))
}
