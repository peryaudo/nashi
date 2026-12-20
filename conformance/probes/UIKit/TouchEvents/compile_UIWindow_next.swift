// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIWindow_next(_ r: Recorder) {
    let _: (UIWindow) -> UIResponder? = { window in window.next }
    r.record("compiled", true)
}
