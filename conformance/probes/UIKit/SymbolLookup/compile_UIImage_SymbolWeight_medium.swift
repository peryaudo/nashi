// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_UIImage_SymbolWeight_medium(_ r: Recorder) {
    let _: UIImage.SymbolWeight = UIImage.SymbolWeight.`medium`
    r.record("compiles", true)
}
