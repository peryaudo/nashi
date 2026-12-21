// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Searchable_compile_DismissSearchAction(_ r: Recorder) {
    func requireSendable<T: Sendable>(_ type: T.Type) {}
    func requireSendableMetatype<T: SendableMetatype>(_ type: T.Type) {}
    requireSendable(DismissSearchAction.self)
    requireSendableMetatype(DismissSearchAction.self)
    let invoke = { (action: DismissSearchAction) in action.callAsFunction() }
    _ = invoke
    r.record("compiles", true)
}
