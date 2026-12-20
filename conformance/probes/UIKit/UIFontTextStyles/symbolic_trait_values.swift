// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_symbolic_trait_values(_ r: Recorder) {
    r.record("bits", [UIFontDescriptor.SymbolicTraits.traitBold.rawValue, UIFontDescriptor.SymbolicTraits.traitItalic.rawValue])
}
