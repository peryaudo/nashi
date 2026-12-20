// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_localizedStandardContains_empty_receiver(_ r: Recorder) {
    r.record("contains", "".localizedStandardContains("beta"))
}
