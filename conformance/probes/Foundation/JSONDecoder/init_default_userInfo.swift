// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_init_default_userInfo(_ r: Recorder) {
    r.record("count", JSONDecoder().userInfo.count)
}
