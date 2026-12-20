// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITextField_text(_ r: Recorder) {
    let _: (UITextField) -> String? = { $0.text }
    let _: (UITextField, String?) -> Void = { $0.text = $1 }
    r.record("compiled", true)
}
