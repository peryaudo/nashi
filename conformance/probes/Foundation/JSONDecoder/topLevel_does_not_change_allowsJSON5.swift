// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_topLevel_does_not_change_allowsJSON5(_ r: Recorder) {
    let decoder = JSONDecoder()
    decoder.assumesTopLevelDictionary = true
    r.record("allowsJSON5", decoder.allowsJSON5)
}
