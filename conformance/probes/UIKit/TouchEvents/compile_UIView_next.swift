// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIView_next(_ r: Recorder) {
    let _: (UIView) -> UIResponder? = { view in view.next }
    r.record("compiled", true)
}
