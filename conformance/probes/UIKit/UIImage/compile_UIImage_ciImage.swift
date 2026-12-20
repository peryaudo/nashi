// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreImage
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_ciImage(_ r: Recorder) {
    let _: (UIImage) -> CIImage? = { $0.ciImage }
    r.record("compiles", true)
}
