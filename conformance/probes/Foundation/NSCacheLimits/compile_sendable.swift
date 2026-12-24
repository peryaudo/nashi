// SPDX-License-Identifier: Apache-2.0
// Compile probe: whether NSCache satisfies a Sendable requirement.
import Foundation
import ProbeKit

func probe_Foundation_NSCacheLimits_compile_sendable(_ r: Recorder) {
    func conforms<T>(_: T.Type) -> Bool { false }
    func conforms<T: Sendable>(_: T.Type) -> Bool { true }
    r.record("sendable", conforms(NSCache<NSString, NSString>.self))
}
