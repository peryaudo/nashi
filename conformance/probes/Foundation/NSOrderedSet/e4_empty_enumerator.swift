// SPDX-License-Identifier: Apache-2.0
// E4: the first nextObject() on the empty set.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_e4_empty_enumerator(_ r: Recorder) {
    r.record("nil", NSOrderedSet().objectEnumerator().nextObject() == nil)
}
