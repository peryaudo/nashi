// SPDX-License-Identifier: Apache-2.0
// U1: %@ with a collection object.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_h_dictionary(_ r: Recorder) {
    NSLog("map: %@", ["k": 1] as NSDictionary)
    r.record("returned", true)
}
