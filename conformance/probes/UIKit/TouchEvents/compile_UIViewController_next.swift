// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIViewController_next(_ r: Recorder) {
    let _: (UIViewController) -> UIResponder? = { controller in controller.next }
    r.record("compiled", true)
}
