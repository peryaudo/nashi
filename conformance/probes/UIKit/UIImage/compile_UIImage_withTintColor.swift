// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_withTintColor(_ r: Recorder) {
    let _: (UIImage, UIColor) -> UIImage = { $0.withTintColor($1) }
    r.record("compiles", true)
}
