// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_flipsForRightToLeftLayoutDirection(_ r: Recorder) {
    let _: (UIImage) -> Bool = { $0.flipsForRightToLeftLayoutDirection }
    r.record("compiles", true)
}
