// SPDX-License-Identifier: Apache-2.0
// X2: an NSArray of four NSDate sorted with compare(_:); index(of:) of an equal date.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_x2_sort_dates_other(_ r: Recorder) {
    let ts: [Double] = [1e9, -1e9, 0.25, 0.125]
    let a = NSArray(array: ts.map { NSDate(timeIntervalSinceReferenceDate: $0) })
    let sorted = a.sortedArray { x, y in (x as! NSDate).compare((y as! NSDate) as Date) }
    r.record("sorted", sorted.map { ($0 as! NSDate).timeIntervalSinceReferenceDate })
    r.record("index", a.index(of: NSDate(timeIntervalSinceReferenceDate: 0.125)))
}
