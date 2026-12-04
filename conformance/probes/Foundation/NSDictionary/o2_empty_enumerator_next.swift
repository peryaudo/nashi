// SPDX-License-Identifier: Apache-2.0
// O2: nextObject() of NSEnumerator(): nil or not. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_o2_empty_enumerator_next(_ r: Recorder) {
    let e = NSEnumerator()
    r.record("is_nil", e.nextObject() == nil)
}
