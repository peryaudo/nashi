// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@Observable private final class Plain {
    var name = "a"
}

@Observable private final class Tagged: Identifiable, @unchecked Sendable {
    let id = 7
}

private func requireSendable<T: Sendable>(_: T.Type) {}
private func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
private func requireCopyable<T: Copyable & Escapable>(_: T.Type) {}
private func requireIdentifiable<T: Identifiable>(_: T.Type) {}

// The constrained overload is chosen only where the conformance holds statically.
private func isSendable<T: Sendable>(_: T.Type) -> Bool { true }
private func isSendable<T>(_: T.Type) -> Bool { false }

@MainActor
func probe_SwiftUI_ObservableEnvironment_compile_conformances_Bindable(_ r: Recorder) {
    requireIdentifiable(Bindable<Tagged>.self)
    requireSendable(Bindable<Tagged>.self)
    requireSendableMetatype(Bindable<Tagged>.self)
    requireCopyable(Bindable<Tagged>.self)
    r.record("sendableOfSendable", isSendable(Bindable<Tagged>.self))
    r.record("sendableOfPlain", isSendable(Bindable<Plain>.self))
    let tagged: Any = Bindable(Tagged())
    let plain: Any = Bindable(Plain())
    r.record("identifiableOfIdentifiable", tagged is any Identifiable)
    r.record("identifiableOfPlain", plain is any Identifiable)
}
