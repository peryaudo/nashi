// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate:Hashable in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_conforms_hashable_other(_ r: Recorder) {
    let f: [any Hashable.Type] = [NSDate.self]
    r.record("count", f.count)
}
