// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_ContentMode_bottomRight(_ r: Recorder) {
    let _: UIView.ContentMode = UIView.ContentMode.bottomRight
    r.record("compiled", true)
}
