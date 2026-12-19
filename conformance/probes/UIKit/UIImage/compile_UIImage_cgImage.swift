// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_cgImage(_ r: Recorder) {
    let _: (UIImage) -> CGImage? = { $0.cgImage }
    r.record("compiles", true)
}
