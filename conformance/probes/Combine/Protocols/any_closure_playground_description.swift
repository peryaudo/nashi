// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the playground description of a type-erased subscriber made of closures.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_playground_description(_ r: Recorder) {
    let erased = AnySubscriber<Int, Never>(receiveValue: { _ in .none })
    let shown = erased.playgroundDescription
    r.record("isString", shown is String)
    r.record("equalsDescription", (shown as? String) == erased.description)
    r.record("text", String(describing: shown))
}
