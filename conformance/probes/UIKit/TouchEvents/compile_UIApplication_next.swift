// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIApplication_next(_ r: Recorder) {
    let _: (UIApplication) -> UIResponder? = { application in application.next }
    r.record("compiled", true)
}
