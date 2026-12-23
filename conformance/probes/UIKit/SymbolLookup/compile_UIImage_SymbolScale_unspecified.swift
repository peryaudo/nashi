// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolScale_unspecified(_ r: Recorder) {
    let _: UIImage.SymbolScale = UIImage.SymbolScale.`unspecified`
    r.record("compiles", true)
}
