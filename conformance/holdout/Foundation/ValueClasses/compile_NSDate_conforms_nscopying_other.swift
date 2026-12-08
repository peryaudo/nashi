// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate:NSCopying in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_conforms_nscopying_other(_ r: Recorder) {
    let f: [any NSCopying.Type] = [NSDate.self]
    r.record("count", f.count)
}
