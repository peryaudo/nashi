// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_withAlignmentRectInsets(_ r: Recorder) {
    let _: (UIImage, UIEdgeInsets) -> UIImage = { $0.withAlignmentRectInsets($1) }
    r.record("compiles", true)
}
