// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct FirstAppOwnershipEquatableView: SwiftUI.View, Equatable {
    var body: some SwiftUI.View { SwiftUI.EmptyView() }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_equatable(_ r: Recorder) {
    let reference = { (view: FirstAppOwnershipEquatableView) in view.equatable() }
    _ = reference
    r.record("compiles", true)
}
