// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolVariableValueMode_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIImage.SymbolVariableValueMode? = { UIImage.SymbolVariableValueMode(rawValue: $0) }
    r.record("compiles", true)
}
