// SPDX-License-Identifier: Apache-2.0
// Compile probe of init(activityType:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_compile_init_activityType(_ r: Recorder) {
    let f: (String) -> NSUserActivity = NSUserActivity.init(activityType:)
    _ = f
    r.record("compiled", true)
}
