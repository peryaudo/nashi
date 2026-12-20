// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_animatedImage_with_duration(_ r: Recorder) {
    let _: ([UIImage], TimeInterval) -> UIImage? = { UIImage.animatedImage(with: $0, duration: $1) }
    r.record("compiles", true)
}
