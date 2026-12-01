// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k8_mutable_sendable_value(_ r: Recorder) {
    func requireSendable<T: Sendable>(_ value: T) -> Bool { true }
    let m = NSMutableString(string: "abc")
    r.record("sendable", requireSendable(m))
}
