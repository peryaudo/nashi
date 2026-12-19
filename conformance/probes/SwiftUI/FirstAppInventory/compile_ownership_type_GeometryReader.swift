// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_GeometryReader(_ r: Recorder) {
    _ = SwiftUI.GeometryReader<SwiftUI.EmptyView>.self
    r.record("compiles", true)
}
