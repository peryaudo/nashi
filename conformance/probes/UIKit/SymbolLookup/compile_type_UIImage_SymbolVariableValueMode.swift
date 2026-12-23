// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_type_UIImage_SymbolVariableValueMode(_ r: Recorder) {
    let _: UIImage.SymbolVariableValueMode.Type = UIImage.SymbolVariableValueMode.self
    r.record("compiles", true)
}
