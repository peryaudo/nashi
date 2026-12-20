// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_SearchableField_compile_refreshable(_ r: Recorder) {
    func reference(_ view: Text, action: @escaping @Sendable () async -> Void) -> some View {
        view.refreshable(action: action)
    }
    _ = reference
    r.record("compiles", true)
}
