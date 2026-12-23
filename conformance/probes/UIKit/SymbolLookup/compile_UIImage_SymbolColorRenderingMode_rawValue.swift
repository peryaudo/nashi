// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolColorRenderingMode_rawValue(_ r: Recorder) {
    let _: (UIImage.SymbolColorRenderingMode) -> Int = { $0.rawValue }
    r.record("compiles", true)
}
