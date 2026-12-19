// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_Section(_ r: Recorder) {
    _ = SwiftUI.Section<SwiftUI.EmptyView, SwiftUI.EmptyView, SwiftUI.EmptyView>.self
    r.record("compiles", true)
}
