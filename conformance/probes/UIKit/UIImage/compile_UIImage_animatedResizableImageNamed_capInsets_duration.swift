// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_animatedResizableImageNamed_capInsets_duration(_ r: Recorder) {
    let _: (String, UIEdgeInsets, TimeInterval) -> UIImage? = { UIImage.animatedResizableImageNamed($0, capInsets: $1, duration: $2) }
    r.record("compiles", true)
}
