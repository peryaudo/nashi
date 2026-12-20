// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_Appearance_compile_EnvironmentValues_isEnabled_set(_ r: Recorder) {
    let reference = { (values: inout EnvironmentValues) in values.isEnabled = false }
    _ = reference
    r.record("compiles", true)
}
