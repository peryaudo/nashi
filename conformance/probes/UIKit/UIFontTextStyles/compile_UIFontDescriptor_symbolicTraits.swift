// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFontDescriptor_symbolicTraits(_ r: Recorder) {
    let _: (UIFontDescriptor) -> UIFontDescriptor.SymbolicTraits = { $0.symbolicTraits }
    r.record("compiled", true)
}
