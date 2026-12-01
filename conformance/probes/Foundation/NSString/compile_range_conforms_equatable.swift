// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_compile_range_conforms_equatable(_ r: Recorder) {
    func require<T: Equatable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSRange.self))
}
