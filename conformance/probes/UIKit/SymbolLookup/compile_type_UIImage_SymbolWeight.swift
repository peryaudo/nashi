// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_compile_type_UIImage_SymbolWeight(_ r: Recorder) {
    let _: UIImage.SymbolWeight.Type = UIImage.SymbolWeight.self
    r.record("compiles", true)
}
