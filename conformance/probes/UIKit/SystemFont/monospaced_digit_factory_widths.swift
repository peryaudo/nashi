// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_monospaced_digit_factory_widths(_ r: Recorder) {
    let font = UIFont.monospacedDigitSystemFont(ofSize: 17, weight: .regular)
    func width(_ character: Character) -> CGFloat {
        (String(repeating: character, count: 8) as NSString).size(withAttributes: [.font: font]).width
    }
    r.record("digits", "0123456789".allSatisfy { abs(width($0) - width("0")) < 0.001 })
    r.record("letters", "iMW".allSatisfy { abs(width($0) - width("i")) < 0.001 })
}
