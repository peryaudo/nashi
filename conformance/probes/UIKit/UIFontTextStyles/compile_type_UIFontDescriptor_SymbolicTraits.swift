// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_type_UIFontDescriptor_SymbolicTraits(_ r: Recorder) {
    let _: UIFontDescriptor.SymbolicTraits.Type = UIFontDescriptor.SymbolicTraits.self
    r.record("compiled", true)
}
