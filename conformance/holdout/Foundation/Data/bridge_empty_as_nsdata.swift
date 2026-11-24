// SPDX-License-Identifier: Apache-2.0
// An empty Data cast to NSData.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_empty_as_nsdata(_ r: Recorder) {
    let n = Data() as NSData
    r.record("length", n.length)
}
