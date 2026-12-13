// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSUserActivityDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

private final class Silent_compile_NSUserActivityDelegate: NSObject, NSUserActivityDelegate {}

func probe_Foundation_NSUserActivity_compile_NSUserActivityDelegate(_ r: Recorder) {
    func require<T: NSUserActivityDelegate>(_ type: T.Type) {}
    require(Silent_compile_NSUserActivityDelegate.self)
    func base(_ d: any NSUserActivityDelegate) -> any NSObjectProtocol { d }
    _ = base
    r.record("compiled", true)
}
