// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_AccessibilityModifiers_compile_attachment_modifier(_ r: Recorder) {
    func requireModifier<M: ViewModifier>(_ type: M.Type) -> M.Body.Type { M.Body.self }
    let body: Any.Type = requireModifier(AccessibilityAttachmentModifier.self)
    r.record("bodyIsNever", body == Never.self)
}
