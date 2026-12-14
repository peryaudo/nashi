// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_suggested_name_round_trip(_ r: Recorder) {
    let p = NSItemProvider()
    p.suggestedName = "b.dat"
    r.record("assigned", p.suggestedName)
    p.suggestedName = nil
    r.record("cleared", p.suggestedName)
}
