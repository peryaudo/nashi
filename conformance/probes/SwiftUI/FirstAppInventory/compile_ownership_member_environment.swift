// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import Foundation

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_environment(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in text.environment(\.locale, Foundation.Locale(identifier: "en_US_POSIX")) }
    _ = reference
    r.record("compiles", true)
}
