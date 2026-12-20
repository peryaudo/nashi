// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFontDescriptor_SymbolicTraits_traitBold(_ r: Recorder) {
    let _: () -> UIFontDescriptor.SymbolicTraits = { UIFontDescriptor.SymbolicTraits.traitBold }
    r.record("compiled", true)
}
