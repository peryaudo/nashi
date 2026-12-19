// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_AnimationOptions_init_rawValue(_ r: Recorder) {
    let _: (UInt) -> UIView.AnimationOptions = { UIView.AnimationOptions(rawValue: $0) }
    r.record("compiled", true)
}
