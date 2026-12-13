// SPDX-License-Identifier: Apache-2.0
// Compile probe of userInfo: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_userInfo(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, [AnyHashable: Any]?> = \NSUserActivity.userInfo
    _ = f
    r.record("compiled", true)
}
