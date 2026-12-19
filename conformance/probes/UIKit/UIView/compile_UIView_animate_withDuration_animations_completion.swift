// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_animate_withDuration_animations_completion(_ r: Recorder) {
    let _: (TimeInterval, @escaping () -> Void, ((Bool) -> Void)?) -> Void = { UIView.animate(withDuration: $0, animations: $1, completion: $2) }
    r.record("compiled", true)
}
