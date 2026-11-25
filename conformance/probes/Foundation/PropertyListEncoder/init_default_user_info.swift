// SPDX-License-Identifier: Apache-2.0
// The user info of a new encoder.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_init_default_user_info(_ r: Recorder) {
    let e = PropertyListEncoder()
    r.record("count", e.userInfo.count)
    r.record("isEmpty", e.userInfo.isEmpty)
}
