// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_topLevel_set_get(_ r: Recorder) {
    let decoder = JSONDecoder()
    decoder.assumesTopLevelDictionary = true
    r.record("on", decoder.assumesTopLevelDictionary)
    decoder.assumesTopLevelDictionary = false
    r.record("off", decoder.assumesTopLevelDictionary)
}
