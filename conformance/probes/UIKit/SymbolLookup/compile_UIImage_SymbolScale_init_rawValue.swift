// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolScale_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIImage.SymbolScale? = { UIImage.SymbolScale(rawValue: $0) }
    r.record("compiles", true)
}
