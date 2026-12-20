// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_animatedResizableImageNamed_capInsets_resizingMode_duration(_ r: Recorder) {
    let _: (String, UIEdgeInsets, UIImage.ResizingMode, TimeInterval) -> UIImage? = { UIImage.animatedResizableImageNamed($0, capInsets: $1, resizingMode: $2, duration: $3) }
    r.record("compiles", true)
}
