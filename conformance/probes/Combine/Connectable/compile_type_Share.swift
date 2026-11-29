// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Share is a class nested in Publishers with the generic parameters its page shows.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_type_Share(_ r: Recorder) {
    func make<U: Publisher>(_: Publishers.Share<U>.Type) {}
    make(Publishers.Share<Just<Int>>.self)
    func object<T: AnyObject>(_: T.Type) {}
    object(Publishers.Share<Just<Int>>.self)
    r.record("compiles", true)
}
