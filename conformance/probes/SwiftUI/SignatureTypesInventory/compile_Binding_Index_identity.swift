// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_SignatureTypesInventory_compile_Binding_Index_identity(_ r: Recorder) {
    func matches<Value: MutableCollection>(_ type: Value.Type) -> Bool {
        ObjectIdentifier(Binding<Value>.Index.self) == ObjectIdentifier(Value.Index.self)
    }

    r.record("arrayMatchesValueIndex", matches([Int].self))
    typealias Values = Dictionary<String, Int>.Values
    r.record("dictionaryValuesMatchValueIndex", matches(Values.self))
    r.record("dictionaryValuesIndexIsInt", ObjectIdentifier(Binding<Values>.Index.self) == ObjectIdentifier(Int.self))
}
