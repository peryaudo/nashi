// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_conforms_strideable(_ r: Recorder) {
    func require<T: Strideable>(_ type: T.Type) -> Bool where T.Stride == TimeInterval { true }
    r.record("conforms", require(Date.self))
}
