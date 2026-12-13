// SPDX-License-Identifier: Apache-2.0
// R1: as r1_responds_nsobject, with other selectors.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_r1_responds_nsobject_other(_ r: Recorder) {
    let o = NSObject()
    r.record("isKindOfClass", o.responds(to: Selector("isKindOfClass:")))
    r.record("performSelector", o.responds(to: Selector("performSelector:")))
    r.record("mutableCopy", o.responds(to: Selector("mutableCopy")))
    r.record("init", o.responds(to: Selector("init")))
    r.record("empty_name_like", o.responds(to: Selector("descriptions")))
    r.record("hash_colon", o.responds(to: Selector("hash:")))
    r.record("superclass", o.responds(to: Selector("superclass")))
}
