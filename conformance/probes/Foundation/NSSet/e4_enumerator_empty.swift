// SPDX-License-Identifier: Apache-2.0
// E4: the first nextObject() of the enumerator of an empty set.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_e4_enumerator_empty(_ r: Recorder) {
    r.record("is_nil", NSSet().objectEnumerator().nextObject() == nil)
}
