// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@Model
private final class ImplicitIdentityModel {
    var title: String = ""

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_Model_implicit_ID(_ r: Recorder) {
    func identityType<M: Identifiable>(_ type: M.Type) -> String {
        String(describing: M.ID.self)
    }

    func memberType<M, Value>(_ type: M.Type, _ getter: (M) -> Value) -> String {
        String(describing: Value.self)
    }

    func accepts<M, Value>(_ type: M.Type, _ getter: (M) -> Value) -> Bool { false }
    func accepts<M>(_ type: M.Type, _ getter: (M) -> PersistentIdentifier) -> Bool { true }

    r.record("identityType", identityType(ImplicitIdentityModel.self))
    r.record("memberType", memberType(ImplicitIdentityModel.self) { model in model.id })
    r.record("persistentIdentifier", accepts(ImplicitIdentityModel.self) { model in model.id })
}
