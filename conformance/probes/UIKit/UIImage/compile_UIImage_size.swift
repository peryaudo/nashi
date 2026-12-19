// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_size(_ r: Recorder) {
    let _: (UIImage) -> CGSize = { $0.size }
    r.record("compiles", true)
}
