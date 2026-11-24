// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_init_default_allowsJSON5(_ r: Recorder) {
    r.record("allowsJSON5", JSONDecoder().allowsJSON5)
}
