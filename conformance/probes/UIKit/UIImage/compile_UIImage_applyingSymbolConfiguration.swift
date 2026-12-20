// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_applyingSymbolConfiguration(_ r: Recorder) {
    let _: (UIImage, UIImage.SymbolConfiguration) -> UIImage? = { $0.applyingSymbolConfiguration($1) }
    r.record("compiles", true)
}
