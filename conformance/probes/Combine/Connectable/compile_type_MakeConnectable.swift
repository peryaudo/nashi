// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MakeConnectable is a structure nested in Publishers with the generic parameters its page shows.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_type_MakeConnectable(_ r: Recorder) {
    func make<U: Publisher>(_: Publishers.MakeConnectable<U>.Type) {}
    make(Publishers.MakeConnectable<Just<Int>>.self)
    r.record("compiles", true)
}
