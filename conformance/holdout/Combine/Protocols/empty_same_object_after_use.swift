// SPDX-License-Identifier: Apache-2.0
// Whether every read of the empty subscription gives the same object.
// The public set observes the same behavior with other inputs in empty_same_object.
import Combine
import ProbeKit

func probe_Combine_Protocols_empty_same_object_after_use(_ r: Recorder) {
    let a = Subscriptions.empty
    a.request(.unlimited)
    a.cancel()
    let b = Subscriptions.empty
    let c = Subscriptions.empty
    r.record("sameObject", (a as AnyObject) === (c as AnyObject) && (b as AnyObject) === (c as AnyObject))
    r.record("sameIdentifier", a.combineIdentifier == c.combineIdentifier && b.combineIdentifier == c.combineIdentifier)
}
