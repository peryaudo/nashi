// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_drawAsPattern(_ r: Recorder) {
    let _: (UIImage, CGRect) -> Void = { $0.drawAsPattern(in: $1) }
    r.record("compiles", true)
}
