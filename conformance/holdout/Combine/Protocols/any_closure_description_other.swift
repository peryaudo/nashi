// SPDX-License-Identifier: Apache-2.0
// The text of a type-erased subscriber made of closures.
// The public set observes the same behavior with other inputs in any_closure_description.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_description_other(_ r: Recorder) {
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let subscriber = AnySubscriber<String, Failed>()
    r.record("description", subscriber.description)
}
