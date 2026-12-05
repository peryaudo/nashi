// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.exchangeObject(at:withObjectAt:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_exchangeObject_at_withObjectAt(_ r: Recorder) {
    let f: (NSMutableArray, Int, Int) -> Void = { $0.exchangeObject(at: $1, withObjectAt: $2) }
    _ = f
    r.record("compiled", true)
}
