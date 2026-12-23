// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolColorRenderingMode_flat(_ r: Recorder) {
    let _: UIImage.SymbolColorRenderingMode = UIImage.SymbolColorRenderingMode.`flat`
    r.record("compiles", true)
}
