// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolConfiguration_init_textStyle(_ r: Recorder) {
    let _: (UIFont.TextStyle) -> UIImage.SymbolConfiguration = { UIImage.SymbolConfiguration(textStyle: $0) }
    r.record("compiles", true)
}
