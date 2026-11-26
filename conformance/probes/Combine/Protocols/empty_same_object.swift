// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether every read of the empty subscription gives the same object.
import Combine
import ProbeKit

func probe_Combine_Protocols_empty_same_object(_ r: Recorder) {
    let a = Subscriptions.empty
    let b = Subscriptions.empty
    r.record("sameObject", (a as AnyObject) === (b as AnyObject))
    r.record("sameIdentifier", a.combineIdentifier == b.combineIdentifier)
}
