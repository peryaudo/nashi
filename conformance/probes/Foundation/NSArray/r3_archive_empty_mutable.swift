// SPDX-License-Identifier: Apache-2.0
// R3: an empty mutable array archived and unarchived: count and mutability.
import Foundation
import ProbeKit

/// Whether an object is an NSMutableArray.
private func isMutable(_ x: Any?) -> Bool { (x as? NSObject)?.isKind(of: NSMutableArray.self) ?? false }

/// Archives an object with secure coding and unarchives it allowing the classes given: the result, or nil and whether either step threw.
private func roundTrip(_ object: Any, _ classes: [AnyClass]) -> (Any?, Bool) {
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data)
        return (back, false)
    } catch {
        return (nil, true)
    }
}

func probe_Foundation_NSArray_r3_archive_empty_mutable(_ r: Recorder) {
    let (back, threw) = roundTrip(NSMutableArray(), [NSMutableArray.self, NSArray.self])
    r.record("threw", threw)
    r.record("count", (back as? NSArray)?.count)
    r.record("mutable", isMutable(back))
}
