// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolConfiguration_init_colorRenderingMode(_ r: Recorder) {
    let _: (UIImage.SymbolColorRenderingMode) -> UIImage.SymbolConfiguration = { UIImage.SymbolConfiguration(colorRenderingMode: $0) }
    r.record("compiles", true)
}
