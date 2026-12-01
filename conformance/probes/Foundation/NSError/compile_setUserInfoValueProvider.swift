// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_setUserInfoValueProvider(_ r: Recorder) {
    let f: (String, (@Sendable (any Error, String) -> Any?)?) -> Void = NSError.setUserInfoValueProvider(forDomain:provider:)
    _ = f
    r.record("compiled", true)
}
