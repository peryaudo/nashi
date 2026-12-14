// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_conforms_Equatable(_ r: Recorder) {
    func require<T: Equatable>(_: T.Type) {}
    require(Bundle.self)
    r.record("compiles", true)
}
