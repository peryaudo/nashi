// SPDX-License-Identifier: Apache-2.0
// C9: NSArray(arrayLiteral:) with no element: the count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_c9_arrayLiteral_none(_ r: Recorder) {
    let make: (Any...) -> NSArray = NSArray.init(arrayLiteral:)
    let a = make()
    r.record("count", a.count)
}
