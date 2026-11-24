// SPDX-License-Identifier: Apache-2.0
// Compile probe: Data is a type whose values can be made and sent.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_type_Data(_ r: Recorder) {
    func need<T: Sendable>(_: T.Type) {}
    need(Data.self)
    let d: Data = Data()
    r.record("count", d.count)
}
