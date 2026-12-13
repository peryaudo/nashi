// SPDX-License-Identifier: Apache-2.0
// C1: isMember(of:) of three instances against four classes.
import Foundation
import ProbeKit

private class Sub: NSObject {}
private final class SubSub: Sub {}
private final class Sibling: NSObject {}


func probe_Foundation_NSObject_c1_member_table(_ r: Recorder) {
    let instances: [(String, NSObject)] = [("NSObject", NSObject()), ("Sub", Sub()), ("SubSub", SubSub())]
    let classes: [(String, AnyClass)] = [("NSObject", NSObject.self), ("Sub", Sub.self), ("SubSub", SubSub.self), ("Sibling", Sibling.self)]
    for (iname, o) in instances {
        for (cname, c) in classes {
            r.record(iname + "_" + cname, o.isMember(of: c))
        }
    }
}
