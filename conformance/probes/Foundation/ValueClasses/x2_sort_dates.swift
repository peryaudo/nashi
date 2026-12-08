// SPDX-License-Identifier: Apache-2.0
// X2: an NSArray of five NSDate sorted with compare(_:); index(of:) of an equal date.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_x2_sort_dates(_ r: Recorder) {
    let ts: [Double] = [5, -2, 3.5, 0, 100]
    let a = NSArray(array: ts.map { NSDate(timeIntervalSinceReferenceDate: $0) })
    let sorted = a.sortedArray { x, y in (x as! NSDate).compare((y as! NSDate) as Date) }
    r.record("sorted", sorted.map { ($0 as! NSDate).timeIntervalSinceReferenceDate })
    r.record("index", a.index(of: NSDate(timeIntervalSinceReferenceDate: 3.5)))
}
