// SPDX-License-Identifier: Apache-2.0
// Compile probe of userActivityWillSave(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_delegate_userActivityWillSave(_ r: Recorder) {
    func use(_ d: any NSUserActivityDelegate) {
        let f: ((NSUserActivity) -> Void)? = d.userActivityWillSave
        _ = f
    }
    _ = use
    r.record("compiled", true)
}
