// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_hash(_ r: Recorder) {
    let _: (UIImage) -> Int = { $0.hash }
    r.record("compiles", true)
}
