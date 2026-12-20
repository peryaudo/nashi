// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_type_UIScrollViewDelegate(_ r: Recorder) {
    let _: (any UIScrollViewDelegate).Type = (any UIScrollViewDelegate).self
    r.record("compiled", true)
}
