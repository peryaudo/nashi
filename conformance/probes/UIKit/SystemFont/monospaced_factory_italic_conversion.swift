// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_monospaced_factory_italic_conversion(_ r: Recorder) {
    let font = UIFont.monospacedSystemFont(ofSize: 17, weight: .regular)
    let converted = font.fontDescriptor.withSymbolicTraits(.traitItalic)
    r.record("isNil", converted == nil)
    r.record("traits", converted.map { $0.symbolicTraits.rawValue })
}
