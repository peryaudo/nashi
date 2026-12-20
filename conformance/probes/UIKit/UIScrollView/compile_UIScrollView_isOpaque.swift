// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_isOpaque(_ r: Recorder) {
    let _: (UIScrollView) -> Bool = { $0.isOpaque }
    let _: (UIScrollView, Bool) -> Void = { $0.isOpaque = $1 }
    r.record("compiled", true)
}
