// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_withBaselineOffset_fromBottom(_ r: Recorder) {
    let _: (UIImage, CGFloat) -> UIImage = { $0.withBaselineOffset(fromBottom: $1) }
    r.record("compiles", true)
}
