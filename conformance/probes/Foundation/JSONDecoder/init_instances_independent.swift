// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_init_instances_independent(_ r: Recorder) {
    let first = JSONDecoder()
    let second = JSONDecoder()
    first.allowsJSON5 = true
    r.record("first", first.allowsJSON5)
    r.record("second", second.allowsJSON5)
}
