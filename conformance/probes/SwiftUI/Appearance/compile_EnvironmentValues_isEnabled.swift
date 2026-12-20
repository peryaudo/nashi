// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_Appearance_compile_EnvironmentValues_isEnabled(_ r: Recorder) {
    let reference = { (values: EnvironmentValues) -> Bool in values.isEnabled }
    _ = reference
    r.record("compiles", true)
}
