// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct FirstAppOwnershipIdentifiable: Identifiable { let id: Int }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_ForEach_init_identifiable(_ r: Recorder) {
    let reference = { (items: [FirstAppOwnershipIdentifiable]) in
        SwiftUI.ForEach(items) { _ in SwiftUI.EmptyView() }
    }
    _ = reference
    r.record("compiles", true)
}
