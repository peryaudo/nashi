// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver:Equatable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_conforms_equatable(_ r: Recorder) {
    func require<T: Equatable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSKeyedUnarchiver.self))
}
