// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_constraints_Binding_BidirectionalCollection(_ r: Recorder) {
    func accepts<T>(_ type: T.Type) -> Bool { false }
    func accepts<T: BidirectionalCollection>(_ type: T.Type) -> Bool { true }

    func unconstrained<V>(_ type: V.Type) -> Bool {
        accepts(Binding<V>.self)
    }
    func sequence<V: Sequence>(_ type: V.Type) -> Bool {
        accepts(Binding<V>.self)
    }
    func collection<V: Collection>(_ type: V.Type) -> Bool {
        accepts(Binding<V>.self)
    }
    func bidirectional<V: BidirectionalCollection>(_ type: V.Type) -> Bool {
        accepts(Binding<V>.self)
    }
    func randomAccess<V: RandomAccessCollection>(_ type: V.Type) -> Bool {
        accepts(Binding<V>.self)
    }
    func mutable<V: MutableCollection>(_ type: V.Type) -> Bool {
        accepts(Binding<V>.self)
    }
    func mutableBidirectional<V: MutableCollection & BidirectionalCollection>(_ type: V.Type) -> Bool {
        accepts(Binding<V>.self)
    }
    func mutableRandomAccess<V: MutableCollection & RandomAccessCollection>(_ type: V.Type) -> Bool {
        accepts(Binding<V>.self)
    }

    r.record("unconstrained", unconstrained([Int].self))
    r.record("sequence", sequence([Int].self))
    r.record("collection", collection([Int].self))
    r.record("bidirectional", bidirectional([Int].self))
    r.record("randomAccess", randomAccess([Int].self))
    r.record("mutable", mutable([Int].self))
    r.record("mutableBidirectional", mutableBidirectional([Int].self))
    r.record("mutableRandomAccess", mutableRandomAccess([Int].self))
    r.record("array", accepts(Binding<[Int]>.self))
    r.record("range", accepts(Binding<Range<Int>>.self))
    r.record("set", accepts(Binding<Set<Int>>.self))
    r.record("sequenceOnly", accepts(Binding<AnySequence<Int>>.self))
    r.record("integer", accepts(Binding<Int>.self))
}
