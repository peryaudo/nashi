// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolConfiguration_init_pointSize(_ r: Recorder) {
    let _: (CGFloat) -> UIImage.SymbolConfiguration = { UIImage.SymbolConfiguration(pointSize: $0) }
    r.record("compiles", true)
}
