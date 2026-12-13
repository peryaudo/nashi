// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableCopying.mutableCopy(with:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSMutableCopying_mutableCopy_with(_ r: Recorder) {
    func f<T: NSMutableCopying>(_ o: T) -> Any { o.mutableCopy(with: nil) }
    let g: (NSArray) -> Any = f
    _ = g
    r.record("compiled", true)
}
