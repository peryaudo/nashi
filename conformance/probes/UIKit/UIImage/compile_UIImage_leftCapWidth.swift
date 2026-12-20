// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_leftCapWidth(_ r: Recorder) {
    let _: (UIImage) -> Int = { $0.leftCapWidth }
    r.record("compiles", true)
}
