// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_type_UIView_AnimationOptions(_ r: Recorder) {
    let _: UIView.AnimationOptions.Type = UIView.AnimationOptions.self
    r.record("compiled", true)
}
