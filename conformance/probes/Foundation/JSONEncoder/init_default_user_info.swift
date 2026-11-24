// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the user info of a new encoder.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_init_default_user_info(_ r: Recorder) {
    let e = JSONEncoder()
    r.record("count", e.userInfo.count)
}
