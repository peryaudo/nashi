// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolConfiguration_init_weight(_ r: Recorder) {
    let _: (UIImage.SymbolWeight) -> UIImage.SymbolConfiguration = { UIImage.SymbolConfiguration(weight: $0) }
    r.record("compiles", true)
}
