// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_clipsToBounds(_ r: Recorder) {
    let _: (UIView) -> Bool = { $0.clipsToBounds }
    let _: (UIView, Bool) -> Void = { $0.clipsToBounds = $1 }
    r.record("compiled", true)
}
