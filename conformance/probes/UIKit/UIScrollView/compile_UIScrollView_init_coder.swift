// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> UIScrollView? = { UIScrollView(coder: $0) }
    r.record("compiled", true)
}
