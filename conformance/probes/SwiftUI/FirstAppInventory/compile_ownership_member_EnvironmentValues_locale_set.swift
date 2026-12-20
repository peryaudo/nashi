// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import Foundation

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_EnvironmentValues_locale_set(_ r: Recorder) {
    let reference = { (values: inout SwiftUI.EnvironmentValues, value: Foundation.Locale) in
        values.locale = value
    }
    _ = reference
    r.record("compiles", true)
}
