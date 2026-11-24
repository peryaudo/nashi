// SPDX-License-Identifier: Apache-2.0
// Compile probe: userInfo can be read and written.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_userInfo(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<JSONEncoder, [CodingUserInfoKey: any Sendable]> = \.userInfo
    _ = k
    r.record("compiles", true)
}
