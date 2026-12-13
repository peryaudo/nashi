// SPDX-License-Identifier: Apache-2.0
// Compile probe of requiredUserInfoKeys: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_requiredUserInfoKeys(_ r: Recorder) {
    let f: ReferenceWritableKeyPath<NSUserActivity, Set<String>?> = \NSUserActivity.requiredUserInfoKeys
    _ = f
    r.record("compiled", true)
}
