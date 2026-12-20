// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryContentModifier: ViewModifier {
    func body(content: Content) -> some View { content }
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewModifier_content_type(_ r: Recorder) {
    func reference<M: ViewModifier>(_ modifier: M, content: M.Content) -> M.Body {
        modifier.body(content: content)
    }
    r.record("contentType", String(describing: InventoryContentModifier.Content.self))
}
