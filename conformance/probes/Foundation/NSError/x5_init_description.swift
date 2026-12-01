// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_x5_init_description(_ r: Recorder) {
    r.record("before", true)
    let e = NSError()
    r.record("description_nonempty", !e.localizedDescription.isEmpty)
}
