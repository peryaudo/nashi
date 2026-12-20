// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_imageFlippedForRightToLeftLayoutDirection(_ r: Recorder) {
    let _: (UIImage) -> UIImage = { $0.imageFlippedForRightToLeftLayoutDirection() }
    r.record("compiles", true)
}
