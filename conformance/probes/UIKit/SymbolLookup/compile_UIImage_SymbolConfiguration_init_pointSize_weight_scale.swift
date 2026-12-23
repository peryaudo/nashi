// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolConfiguration_init_pointSize_weight_scale(_ r: Recorder) {
    let _: (CGFloat, UIImage.SymbolWeight, UIImage.SymbolScale) -> UIImage.SymbolConfiguration = { UIImage.SymbolConfiguration(pointSize: $0, weight: $1, scale: $2) }
    r.record("compiles", true)
}
