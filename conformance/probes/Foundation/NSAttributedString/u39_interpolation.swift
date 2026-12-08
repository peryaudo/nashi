// SPDX-License-Identifier: Apache-2.0
// U39: the key of raw value "k" in string interpolation.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u39_interpolation(_ r: Recorder) {
    let k = NSAttributedString.Key("k")
    r.record("text", "\(k)")
}
