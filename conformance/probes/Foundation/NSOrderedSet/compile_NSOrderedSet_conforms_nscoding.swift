// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_conforms_nscoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_conforms_nscoding(_ r: Recorder) {
    func require<T: NSCoding>(_ type: T.Type) -> Bool { true }
    func encode<T: NSCoding>(_ value: T, _ coder: NSCoder) { value.encode(with: coder) }
    let immutable: (NSOrderedSet, NSCoder) -> Void = encode
    let mutable: (NSMutableOrderedSet, NSCoder) -> Void = encode
    _ = (immutable, mutable)
    r.record("conforms", require(NSOrderedSet.self))
}
