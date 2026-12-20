// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ContentBuilder_typealias(_ r: Recorder) {
    let _: ViewBuilder.Type = ContentBuilder.self
    r.record("compiles", true)
}
