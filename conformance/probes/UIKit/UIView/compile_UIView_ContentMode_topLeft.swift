// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_ContentMode_topLeft(_ r: Recorder) {
    let _: UIView.ContentMode = UIView.ContentMode.topLeft
    r.record("compiled", true)
}
