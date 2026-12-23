// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolVariableValueMode_automatic(_ r: Recorder) {
    let _: UIImage.SymbolVariableValueMode = UIImage.SymbolVariableValueMode.`automatic`
    r.record("compiles", true)
}
