// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_highlightedImage(_ r: Recorder) {
    let _: (UIImageView) -> UIImage? = { $0.highlightedImage }
    let _: (UIImageView, UIImage?) -> Void = { $0.highlightedImage = $1 }
    r.record("compiled", true)
}
