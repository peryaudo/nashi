// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct FirstAppOwnershipModifier: SwiftUI.ViewModifier {
    func body(content: Content) -> some SwiftUI.View { content }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_modifier(_ r: Recorder) {
    let reference = { (text: SwiftUI.Text) in text.modifier(FirstAppOwnershipModifier()) }
    _ = reference
    r.record("compiles", true)
}
