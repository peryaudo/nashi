// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_CGImage_legacy(_ r: Recorder) {
    let _: (CGImage) -> UIImage = { UIImage(CGImage: $0) }
    r.record("compiles", true)
}
