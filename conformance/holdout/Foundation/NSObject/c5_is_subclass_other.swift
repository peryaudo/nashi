// SPDX-License-Identifier: Apache-2.0
// C5: as c5_is_subclass, with Foundation classes.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_c5_is_subclass_other(_ r: Recorder) {
    r.record("mstring_of_nsstring", NSMutableString.isSubclass(of: NSString.self))
    r.record("nsstring_of_mstring", NSString.isSubclass(of: NSMutableString.self))
    r.record("nsnumber_of_nsvalue", NSNumber.isSubclass(of: NSValue.self))
    r.record("nsstring_of_nsstring", NSString.isSubclass(of: NSString.self))
}
