// SPDX-License-Identifier: Apache-2.0
// Compile probe of addUserInfoEntries(from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_addUserInfoEntries(_ r: Recorder) {
    let f: (NSUserActivity) -> ([AnyHashable: Any]) -> Void = NSUserActivity.addUserInfoEntries(from:)
    _ = f
    r.record("compiled", true)
}
