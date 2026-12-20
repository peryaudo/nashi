// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFontDescriptor_SymbolicTraits_init_rawValue(_ r: Recorder) {
    let _: (UInt32) -> UIFontDescriptor.SymbolicTraits = UIFontDescriptor.SymbolicTraits.init(rawValue:)
    r.record("compiled", true)
}
