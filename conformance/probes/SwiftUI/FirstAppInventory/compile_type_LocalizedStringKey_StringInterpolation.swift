// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_LocalizedStringKey_StringInterpolation(_ r: Recorder) {
    _ = LocalizedStringKey.StringInterpolation.self
    r.record("compiles", true)
}
