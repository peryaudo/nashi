// SPDX-License-Identifier: Apache-2.0
// C5: isSubclass(of:) over a three-class chain.
import Foundation
import ProbeKit

private class Sub: NSObject {}
private final class SubSub: Sub {}
private final class Sibling: NSObject {}


private class Plain {}

func probe_Foundation_NSObject_c5_is_subclass(_ r: Recorder) {
    r.record("nsobject_of_nsobject", NSObject.isSubclass(of: NSObject.self))
    r.record("sub_of_nsobject", Sub.isSubclass(of: NSObject.self))
    r.record("subsub_of_sub", SubSub.isSubclass(of: Sub.self))
    r.record("nsobject_of_sub", NSObject.isSubclass(of: Sub.self))
    r.record("sub_of_sibling", Sub.isSubclass(of: Sibling.self))
    r.record("sub_of_plain", Sub.isSubclass(of: Plain.self))
}
