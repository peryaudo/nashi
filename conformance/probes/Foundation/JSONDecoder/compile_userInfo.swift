// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_userInfo(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<JSONDecoder, [CodingUserInfoKey: any Sendable]> = \JSONDecoder.userInfo
    _ = path
    r.record("compiled", true)
}
