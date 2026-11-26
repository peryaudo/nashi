// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the identifier of the empty subscription is the one made from the object.
import Combine
import ProbeKit

func probe_Combine_Protocols_empty_identifier_is_object_identifier(_ r: Recorder) {
    let subscription = Subscriptions.empty
    r.record("equal", subscription.combineIdentifier == CombineIdentifier(subscription as AnyObject))
}
