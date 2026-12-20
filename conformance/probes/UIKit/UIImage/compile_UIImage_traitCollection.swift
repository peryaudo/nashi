// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_traitCollection(_ r: Recorder) {
    let _: (UIImage) -> UITraitCollection = { $0.traitCollection }
    r.record("compiles", true)
}
