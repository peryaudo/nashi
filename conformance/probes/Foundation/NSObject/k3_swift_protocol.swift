// SPDX-License-Identifier: Apache-2.0
// K3: conforms(to:) with a protocol that is the receiver does not adopt.
import Foundation
import ProbeKit

private final class Impl: NSObject {}

func probe_Foundation_NSObject_k3_swift_protocol(_ r: Recorder) {
    r.record("conforms", Impl().conforms(to: NSCopying.self))
}
