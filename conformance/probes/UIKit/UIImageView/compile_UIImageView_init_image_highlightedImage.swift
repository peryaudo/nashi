// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_init_image_highlightedImage(_ r: Recorder) {
    let _: (UIImage?, UIImage?) -> UIImageView = { UIImageView(image: $0, highlightedImage: $1) }
    r.record("compiled", true)
}
