// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolWeight_fontWeight(_ r: Recorder) {
    let _: (UIImage.SymbolWeight) -> UIFont.Weight = { $0.fontWeight() }
    r.record("compiles", true)
}
