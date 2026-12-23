// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolConfiguration_init_scale(_ r: Recorder) {
    let _: (UIImage.SymbolScale) -> UIImage.SymbolConfiguration = { UIImage.SymbolConfiguration(scale: $0) }
    r.record("compiles", true)
}
