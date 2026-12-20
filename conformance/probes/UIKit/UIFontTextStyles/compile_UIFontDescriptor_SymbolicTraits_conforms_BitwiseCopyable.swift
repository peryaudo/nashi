// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFontDescriptor_SymbolicTraits_conforms_BitwiseCopyable(_ r: Recorder) {
    func require<T: BitwiseCopyable>(_ type: T.Type) {}
    require(UIFontDescriptor.SymbolicTraits.self)
    r.record("compiled", true)
}
