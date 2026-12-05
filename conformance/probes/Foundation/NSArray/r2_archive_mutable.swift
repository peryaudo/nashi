// SPDX-License-Identifier: Apache-2.0
// R2: an NSMutableArray archived and unarchived allowing NSMutableArray: equal and mutable.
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

func probe_Foundation_NSArray_r2_archive_mutable(_ r: Recorder) {
    let m = NSMutableArray(array: ["a", "b", 3] as [Any])
    let (back, threw) = roundTrip(m, [NSMutableArray.self, NSArray.self, NSString.self, NSNumber.self])
    r.record("threw", threw)
    r.record("equal", (back as? NSArray)?.isEqual(m) ?? false)
    r.record("mutable", isMutable(back))
}
