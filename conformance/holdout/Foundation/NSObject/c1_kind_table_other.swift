// SPDX-License-Identifier: Apache-2.0
// C1: as c1_kind_table, with Foundation classes.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_c1_kind_table_other(_ r: Recorder) {
    let s = NSMutableString()
    r.record("mstring_nsstring", s.isKind(of: NSString.self))
    r.record("mstring_nsmutablestring", s.isKind(of: NSMutableString.self))
    r.record("mstring_nsnumber", s.isKind(of: NSNumber.self))
    r.record("mstring_member_nsstring", s.isMember(of: NSString.self))
    r.record("mstring_member_nsmutablestring", s.isMember(of: NSMutableString.self))
    r.record("object_member_nsobject", NSObject().isMember(of: NSObject.self))
}
