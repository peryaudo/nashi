// SPDX-License-Identifier: Apache-2.0
// U39: String(reflecting:) of the key of raw value "k".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u39_reflecting(_ r: Recorder) {
    r.record("text", String(reflecting: NSAttributedString.Key("k")))
}
