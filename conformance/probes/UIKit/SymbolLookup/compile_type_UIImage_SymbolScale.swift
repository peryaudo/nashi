// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_type_UIImage_SymbolScale(_ r: Recorder) {
    let _: UIImage.SymbolScale.Type = UIImage.SymbolScale.self
    r.record("compiles", true)
}
