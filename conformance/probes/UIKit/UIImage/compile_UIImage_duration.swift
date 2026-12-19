// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_duration(_ r: Recorder) {
    let _: (UIImage) -> TimeInterval = { $0.duration }
    r.record("compiles", true)
}
