// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_init_default_assumesTopLevelDictionary(_ r: Recorder) {
    r.record("assumesTopLevelDictionary", JSONDecoder().assumesTopLevelDictionary)
}
