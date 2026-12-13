// SPDX-License-Identifier: Apache-2.0
// Compile probe of userActivityWasContinued(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_delegate_userActivityWasContinued(_ r: Recorder) {
    func use(_ d: any NSUserActivityDelegate) {
        let f: ((NSUserActivity) -> Void)? = d.userActivityWasContinued
        _ = f
    }
    _ = use
    r.record("compiled", true)
}
