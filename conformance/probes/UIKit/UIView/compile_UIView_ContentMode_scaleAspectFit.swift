// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_ContentMode_scaleAspectFit(_ r: Recorder) {
    let _: UIView.ContentMode = UIView.ContentMode.scaleAspectFit
    r.record("compiled", true)
}
