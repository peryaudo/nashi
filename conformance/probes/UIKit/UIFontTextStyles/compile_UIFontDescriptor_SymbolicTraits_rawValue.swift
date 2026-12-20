// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFontDescriptor_SymbolicTraits_rawValue(_ r: Recorder) {
    let _: (UIFontDescriptor.SymbolicTraits) -> UInt32 = { $0.rawValue }
    r.record("compiled", true)
}
