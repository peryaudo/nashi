// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolConfiguration_init_variableValueMode(_ r: Recorder) {
    let _: (UIImage.SymbolVariableValueMode) -> UIImage.SymbolConfiguration = { UIImage.SymbolConfiguration(variableValueMode: $0) }
    r.record("compiles", true)
}
