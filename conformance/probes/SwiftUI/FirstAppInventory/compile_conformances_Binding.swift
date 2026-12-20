// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryIdentifiable: Identifiable { let id: Int }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_Binding(_ r: Recorder) {
    let compile = {
        func require0<T: BidirectionalCollection>(_ type: T.Type) {}
        require0(Binding<[Int]>.self)
        func require1<T: Collection>(_ type: T.Type) {}
        require1(Binding<[Int]>.self)
        func require2<T: DynamicProperty>(_ type: T.Type) {}
        require2(Binding<Int>.self)
        func require3<T: Identifiable>(_ type: T.Type) {}
        require3(Binding<InventoryIdentifiable>.self)
        func require4<T: RandomAccessCollection>(_ type: T.Type) {}
        require4(Binding<[Int]>.self)
        func require5<T: Sendable>(_ type: T.Type) {}
        require5(Binding<Int>.self)
        func require6<T: SendableMetatype>(_ type: T.Type) {}
        require6(Binding<Int>.self)
        func require7<T: Sequence>(_ type: T.Type) {}
        require7(Binding<[Int]>.self)
    }
    _ = compile
    r.record("compiles", true)
}
