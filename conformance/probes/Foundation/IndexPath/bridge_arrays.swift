// SPDX-License-Identifier: Apache-2.0
// arrays of IndexPath and NSIndexPath.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_bridge_arrays(_ r: Recorder) {
    let ps: [IndexPath] = [[0], [1, 2]]
    let arr = ps as NSArray
    r.record("count", arr.count)
    r.record("classes", (0..<arr.count).map { NSStringFromClass(type(of: arr[$0] as AnyObject)) })
    let nsArr: NSArray = [NSIndexPath(index: 5), NSIndexPath(indexes: [6, 7], length: 2)]
    let back = nsArr as? [IndexPath]
    r.record("cast", back.map { $0.map { Array($0) } })
}
