// SPDX-License-Identifier: Apache-2.0
// K3: whether a value of NSCountedSet can be passed where Sendable is required.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_k3_sendable_nscountedset(_ r: Recorder) {
    func send<T: Sendable>(_ value: T) -> Bool { true }
    r.record("sendable", send(NSCountedSet(capacity: 0)))
}
