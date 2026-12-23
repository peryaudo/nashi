// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolColorRenderingMode_automatic(_ r: Recorder) {
    let _: UIImage.SymbolColorRenderingMode = UIImage.SymbolColorRenderingMode.`automatic`
    r.record("compiles", true)
}
