// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_ContentMode_scaleAspectFill(_ r: Recorder) {
    let _: UIView.ContentMode = UIView.ContentMode.scaleAspectFill
    r.record("compiled", true)
}
