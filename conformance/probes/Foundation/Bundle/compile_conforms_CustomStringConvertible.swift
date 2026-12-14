// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_conforms_CustomStringConvertible(_ r: Recorder) {
    func require<T: CustomStringConvertible>(_: T.Type) {}
    require(Bundle.self)
    r.record("compiles", true)
}
