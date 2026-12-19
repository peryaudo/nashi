// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_capInsets(_ r: Recorder) {
    let _: (UIImage) -> UIEdgeInsets = { $0.capInsets }
    r.record("compiles", true)
}
