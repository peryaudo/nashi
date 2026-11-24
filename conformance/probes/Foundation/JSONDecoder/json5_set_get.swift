// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_json5_set_get(_ r: Recorder) {
    let decoder = JSONDecoder()
    decoder.allowsJSON5 = true
    r.record("on", decoder.allowsJSON5)
    decoder.allowsJSON5 = false
    r.record("off", decoder.allowsJSON5)
}
