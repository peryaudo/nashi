// SPDX-License-Identifier: Apache-2.0
// R5: conforms(to:) of instances and classes.
import Foundation
import ProbeKit

@objc private protocol Q { @objc func q() }
@objc private protocol P: Q { @objc func p() }
@objc private protocol Lonely { @objc func lonely() }
private class Sub: NSObject, P {
    @objc func p() {}
    @objc func q() {}
}
private final class SubSub: Sub {}
private final class Other: NSObject {
    @objc func lonely() {}
}


func probe_Foundation_NSObject_r5_conforms(_ r: Recorder) {
    r.record("sub_p", Sub().conforms(to: P.self))
    r.record("sub_q", Sub().conforms(to: Q.self))
    r.record("subsub_p", SubSub().conforms(to: P.self))
    r.record("other_p", Other().conforms(to: P.self))
    r.record("nsobject_nsobjectprotocol", NSObject().conforms(to: NSObjectProtocol.self))
    r.record("nsobject_nscopying", NSObject().conforms(to: NSCopying.self))
    r.record("other_lonely", Other().conforms(to: Lonely.self))
    r.record("class_sub_p", Sub.conforms(to: P.self))
    r.record("class_sub_q", Sub.conforms(to: Q.self))
    r.record("class_subsub_p", SubSub.conforms(to: P.self))
    r.record("class_other_p", Other.conforms(to: P.self))
}
