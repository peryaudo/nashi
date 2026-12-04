// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoding.encode(with:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoding_encode_with(_ r: Recorder) {
    func write<T: NSCoding>(_ value: T, _ coder: NSCoder) { value.encode(with: coder) }
    let f: (NSString, NSCoder) -> Void = write
    _ = f
    r.record("compiled", true)
}
