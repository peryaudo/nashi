// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary:Hashable, in another form than the public probe compile_NSDictionary_conforms_hashable.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_conforms_hashable_other(_ r: Recorder) {
    func hashes<T: Hashable>(_ value: T) -> Int { value.hashValue }
    let f: (NSDictionary) -> Int = { hashes($0) }
    _ = f
    r.record("conforms", true)
}
