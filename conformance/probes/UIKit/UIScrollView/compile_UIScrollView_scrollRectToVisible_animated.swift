// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_scrollRectToVisible_animated(_ r: Recorder) {
    let _: (UIScrollView, CGRect, Bool) -> Void = { $0.scrollRectToVisible($1, animated: $2) }
    r.record("compiled", true)
}
