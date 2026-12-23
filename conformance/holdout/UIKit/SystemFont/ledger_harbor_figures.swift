// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_ledger_harbor_figures(_ r: Recorder) {
    let font = UIFont.monospacedDigitSystemFont(ofSize: 24, weight: .semibold)
    func width(_ string: String) -> CGFloat {
        (string as NSString).size(withAttributes: [.font: font]).width
    }
    r.record("figures", abs(width("111111") - width("904728")) < 0.001)
    r.record("letters", abs(width("llllll") - width("mmmmmm")) < 0.001)
    r.record("plain", font == UIFont.systemFont(ofSize: 24, weight: .semibold))
    r.record("traits", font.fontDescriptor.symbolicTraits.rawValue)
}
