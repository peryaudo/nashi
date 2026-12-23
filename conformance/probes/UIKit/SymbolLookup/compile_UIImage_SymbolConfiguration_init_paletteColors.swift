// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolConfiguration_init_paletteColors(_ r: Recorder) {
    let _: ([UIColor]) -> UIImage.SymbolConfiguration = { UIImage.SymbolConfiguration(paletteColors: $0) }
    r.record("compiles", true)
}
