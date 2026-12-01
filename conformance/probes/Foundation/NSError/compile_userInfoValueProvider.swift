// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_userInfoValueProvider(_ r: Recorder) {
    let f: (String) -> (@Sendable (any Error, String) -> Any?)? = NSError.userInfoValueProvider(forDomain:)
    _ = f
    r.record("compiled", true)
}
