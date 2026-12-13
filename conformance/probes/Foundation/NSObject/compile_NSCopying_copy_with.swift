// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCopying.copy(with:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSCopying_copy_with(_ r: Recorder) {
    func f<T: NSCopying>(_ o: T) -> Any { o.copy(with: nil) }
    let g: (NSArray) -> Any = f
    _ = g
    r.record("compiled", true)
}
