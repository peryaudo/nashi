// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_encode_with(_ r: Recorder) {
    let encode: (NSOrderedSet) -> (NSCoder) -> Void = NSOrderedSet.encode(with:)
    let encodeMutable: (NSMutableOrderedSet) -> (NSCoder) -> Void = { $0.encode(with:) }
    _ = (encode, encodeMutable)
    r.record("compiled", true)
}
