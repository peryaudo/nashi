// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFontDescriptor_withSymbolicTraits(_ r: Recorder) {
    let _: (UIFontDescriptor, UIFontDescriptor.SymbolicTraits) -> UIFontDescriptor? = { $0.withSymbolicTraits($1) }
    r.record("compiled", true)
}
