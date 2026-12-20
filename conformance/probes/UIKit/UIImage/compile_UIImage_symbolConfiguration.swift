// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_symbolConfiguration(_ r: Recorder) {
    let _: (UIImage) -> UIImage.SymbolConfiguration? = { $0.symbolConfiguration }
    r.record("compiles", true)
}
