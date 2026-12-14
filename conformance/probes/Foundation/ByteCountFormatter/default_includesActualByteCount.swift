// SPDX-License-Identifier: Apache-2.0
// U3: the value of includesActualByteCount on a fresh formatter.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_default_includesActualByteCount(_ r: Recorder) {
    let f = ByteCountFormatter()
    r.record("includesActualByteCount", f.includesActualByteCount)
}
