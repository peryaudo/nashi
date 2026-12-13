// SPDX-License-Identifier: Apache-2.0
// K3: conforms(to:) with a protocol that is not @objc.
import Foundation
import ProbeKit

private protocol SwiftOnly {}
private final class Impl: NSObject, SwiftOnly {}

func probe_Foundation_NSObject_k3_swift_protocol(_ r: Recorder) {
    r.record("conforms", Impl().conforms(to: SwiftOnly.self))
}
