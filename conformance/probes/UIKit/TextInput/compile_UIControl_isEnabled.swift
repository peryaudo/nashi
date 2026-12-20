// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TextInput_compile_UIControl_isEnabled(_ r: Recorder) {
    let _: (UIControl) -> Bool = { $0.isEnabled }
    let _: (UIControl, Bool) -> Void = { $0.isEnabled = $1 }
    r.record("compiled", true)
}
