// SPDX-License-Identifier: Apache-2.0
// casts through Any and AnyObject.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_bridge_any_casts(_ r: Recorder) {
    let ns = NSIndexPath(indexes: [1, 2], length: 2)
    r.record("anyToIndexPath", ((ns as Any) as? IndexPath).map { Array($0) })
    r.record("anyObjectToIndexPath", ((ns as AnyObject) as? IndexPath).map { Array($0) })
    let ip: IndexPath = [1, 2]
    r.record("valueToNS", ((ip as Any) as? NSIndexPath).map { $0.length })
}
