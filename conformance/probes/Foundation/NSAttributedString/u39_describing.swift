// SPDX-License-Identifier: Apache-2.0
// U39: String(describing:) of the key of raw value "k".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u39_describing(_ r: Recorder) {
    r.record("text", String(describing: NSAttributedString.Key("k")))
}
