// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolConfiguration_init_pointSize_weight(_ r: Recorder) {
    let _: (CGFloat, UIImage.SymbolWeight) -> UIImage.SymbolConfiguration = { UIImage.SymbolConfiguration(pointSize: $0, weight: $1) }
    r.record("compiles", true)
}
