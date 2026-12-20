// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import Foundation

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_EnvironmentValues_locale(_ r: Recorder) {
    let reference = { (values: SwiftUI.EnvironmentValues) -> Foundation.Locale in values.locale }
    _ = reference
    r.record("compiles", true)
}
