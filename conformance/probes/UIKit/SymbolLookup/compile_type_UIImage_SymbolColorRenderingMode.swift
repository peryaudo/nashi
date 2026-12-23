// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_type_UIImage_SymbolColorRenderingMode(_ r: Recorder) {
    let _: UIImage.SymbolColorRenderingMode.Type = UIImage.SymbolColorRenderingMode.self
    r.record("compiles", true)
}
