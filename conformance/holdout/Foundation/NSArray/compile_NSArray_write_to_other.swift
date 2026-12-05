// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.write(to:), in another form than the public probe compile_NSArray_write_to.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_write_to_other(_ r: Recorder) {
    let f: (NSArray, URL) -> Bool = { a, u in (try? a.write(to: u)) != nil }
    _ = f
    r.record("compiled", true)
}
