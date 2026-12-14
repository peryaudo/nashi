// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_conforms_Hashable(_ r: Recorder) {
    func require<T: Hashable>(_: T.Type) {}
    require(Bundle.self)
    r.record("compiles", true)
}
