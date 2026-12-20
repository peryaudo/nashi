// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_init_frame(_ r: Recorder) {
    let _: (CGRect) -> UIScrollView = { UIScrollView(frame: $0) }
    r.record("compiled", true)
}
