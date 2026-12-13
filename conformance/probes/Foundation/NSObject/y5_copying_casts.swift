// SPDX-License-Identifier: Apache-2.0
// Y5: casts to NSCopying and NSMutableCopying.
import Foundation
import ProbeKit

private final class Copier: NSObject, NSCopying {
    func copy(with zone: NSZone? = nil) -> Any { self }
}

func probe_Foundation_NSObject_y5_copying_casts(_ r: Recorder) {
    r.record("copier_nscopying", (Copier() as AnyObject) is NSCopying)
    r.record("copier_nsmutablecopying", (Copier() as AnyObject) is NSMutableCopying)
    r.record("nsobject_nscopying", (NSObject() as AnyObject) is NSCopying)
    r.record("copier_conforms", Copier().conforms(to: NSCopying.self))
}
