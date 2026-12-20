// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TextInput_compile_field_initializer(_ r: Recorder) {
    let _: (CGRect) -> UITextField = { UITextField(frame: $0) }
    r.record("compiled", true)
}
