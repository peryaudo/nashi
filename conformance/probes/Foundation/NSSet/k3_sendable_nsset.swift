// SPDX-License-Identifier: Apache-2.0
// K3: whether a value of NSSet, which [NS] lists without Sendable, can be passed where Sendable is required.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_k3_sendable_nsset(_ r: Recorder) {
    func send<T: Sendable>(_ value: T) -> Bool { true }
    r.record("sendable", send(NSSet()))
}
