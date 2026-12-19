// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_stopAnimating(_ r: Recorder) {
    let _: (UIImageView) -> Void = { $0.stopAnimating() }
    r.record("compiled", true)
}
