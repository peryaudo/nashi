// SPDX-License-Identifier: Apache-2.0
import SwiftData
import Observation
import ProbeKit

@Model
private final class ConstraintModel {
    var title: String = ""
    @Transient var draft: String = ""

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_constraints_Model(_ r: Recorder) {
    func persistent<T>(_ type: T.Type) -> Bool { false }
    func persistent<T: PersistentModel>(_ type: T.Type) -> Bool { true }
    func observable<T>(_ type: T.Type) -> Bool { false }
    func observable<T: Observable>(_ type: T.Type) -> Bool { true }
    func hashable<T>(_ type: T.Type) -> Bool { false }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func identifiable<T>(_ type: T.Type) -> Bool { false }
    func identifiable<T: Identifiable>(_ type: T.Type) -> Bool { true }
    func sendable<T>(_ type: T.Type) -> Bool { false }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }

    r.record("persistentModel", persistent(ConstraintModel.self))
    r.record("observable", observable(ConstraintModel.self))
    r.record("hashable", hashable(ConstraintModel.self))
    r.record("identifiable", identifiable(ConstraintModel.self))
    r.record("sendable", sendable(ConstraintModel.self))
}
