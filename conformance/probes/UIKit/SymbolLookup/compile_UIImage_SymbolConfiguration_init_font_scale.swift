// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolConfiguration_init_font_scale(_ r: Recorder) {
    let _: (UIFont, UIImage.SymbolScale) -> UIImage.SymbolConfiguration = { UIImage.SymbolConfiguration(font: $0, scale: $1) }
    r.record("compiles", true)
}
