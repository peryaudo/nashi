// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolConfiguration_configurationWithoutPointSizeAndWeight(_ r: Recorder) {
    let _: (UIImage.SymbolConfiguration) -> UIImage.SymbolConfiguration = { $0.configurationWithoutPointSizeAndWeight() }
    r.record("compiles", true)
}
