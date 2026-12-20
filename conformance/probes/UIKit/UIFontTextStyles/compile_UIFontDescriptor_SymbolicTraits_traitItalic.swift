// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFontDescriptor_SymbolicTraits_traitItalic(_ r: Recorder) {
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.traitItalic }
    r.record("compiled", true)
}
