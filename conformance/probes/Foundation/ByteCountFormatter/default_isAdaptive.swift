// SPDX-License-Identifier: Apache-2.0
// U3: the value of isAdaptive on a fresh formatter.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_default_isAdaptive(_ r: Recorder) {
    let f = ByteCountFormatter()
    r.record("isAdaptive", f.isAdaptive)
}
