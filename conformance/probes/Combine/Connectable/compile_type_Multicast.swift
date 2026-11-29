// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Multicast is a class nested in Publishers with the generic parameters its page shows.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_type_Multicast(_ r: Recorder) {
    func make<U: Publisher, S: Subject>(_: Publishers.Multicast<U, S>.Type) where S.Output == U.Output, S.Failure == U.Failure {}
    make(Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>.self)
    func object<T: AnyObject>(_: T.Type) {}
    object(Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>.self)
    r.record("compiles", true)
}
