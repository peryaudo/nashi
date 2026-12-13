// SPDX-License-Identifier: Apache-2.0
// another array bridge.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_bridge_arrays_other(_ r: Recorder) {
    let nsArr: NSArray = [NSIndexPath(indexes: [9, 9, 9], length: 3)]
    r.record("cast", (nsArr as? [IndexPath]).map { $0.map { Array($0) } })
    r.record("fromValues", ([[3]] as [IndexPath] as NSArray).count)
}
