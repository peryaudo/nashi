// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_layoutSubviews(_ r: Recorder) {
    let _: (UIScrollView) -> Void = { $0.layoutSubviews() }
    r.record("compiled", true)
}
