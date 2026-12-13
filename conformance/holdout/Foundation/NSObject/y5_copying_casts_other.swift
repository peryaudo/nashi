// SPDX-License-Identifier: Apache-2.0
// Y5: as y5_copying_casts, with a mutable-copying class.
import Foundation
import ProbeKit

private final class Both: NSObject, NSCopying, NSMutableCopying {
    func copy(with zone: NSZone? = nil) -> Any { self }
    func mutableCopy(with zone: NSZone? = nil) -> Any { self }
}

func probe_Foundation_NSObject_y5_copying_casts_other(_ r: Recorder) {
    r.record("both_nscopying", (Both() as AnyObject) is NSCopying)
    r.record("both_nsmutablecopying", (Both() as AnyObject) is NSMutableCopying)
    r.record("both_conforms_mutable", Both().conforms(to: NSMutableCopying.self))
    r.record("nsobject_nsmutablecopying", (NSObject() as AnyObject) is NSMutableCopying)
}
