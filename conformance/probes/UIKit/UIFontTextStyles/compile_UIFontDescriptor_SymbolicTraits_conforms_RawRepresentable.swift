// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFontDescriptor_SymbolicTraits_conforms_RawRepresentable(_ r: Recorder) {
    func require<T: RawRepresentable>(_ type: T.Type) {}
    require(UIFontDescriptor.SymbolicTraits.self)
    r.record("compiled", true)
}
