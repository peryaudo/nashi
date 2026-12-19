// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_AnimationTransition_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIView.AnimationTransition? = { UIView.AnimationTransition(rawValue: $0) }
    r.record("compiled", true)
}
