// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSecureCoding.supportsSecureCoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSSecureCoding_supportsSecureCoding(_ r: Recorder) {
    func read<T: NSSecureCoding>(_ type: T.Type) -> Bool { T.supportsSecureCoding }
    let f: (NSString.Type) -> Bool = read
    _ = f
    r.record("compiled", true)
}
