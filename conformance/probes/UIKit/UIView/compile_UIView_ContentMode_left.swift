// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_ContentMode_left(_ r: Recorder) {
    let _: UIView.ContentMode = UIView.ContentMode.left
    r.record("compiled", true)
}
