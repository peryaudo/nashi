// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UITextField_compile_UITextField_placeholder(_ r: Recorder) {
    let _: (UITextField) -> String? = { $0.placeholder }
    let _: (UITextField, String?) -> Void = { $0.placeholder = $1 }
    r.record("compiled", true)
}
