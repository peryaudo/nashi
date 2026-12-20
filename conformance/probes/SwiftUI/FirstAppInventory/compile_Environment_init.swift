// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Environment_init(_ r: Recorder) {
    let reference = {
        let _: Environment<ColorScheme> = Environment(\.colorScheme)
    }
    _ = reference
    r.record("compiles", true)
}
