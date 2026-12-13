// SPDX-License-Identifier: Apache-2.0
// R1: responds(to:) of an NSObject for methods it has and does not have.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_r1_responds_nsobject(_ r: Recorder) {
    let o = NSObject()
    r.record("description", o.responds(to: Selector("description")))
    r.record("hash", o.responds(to: Selector("hash")))
    r.record("isEqual_colon", o.responds(to: Selector("isEqual:")))
    r.record("isEqual_no_colon", o.responds(to: Selector("isEqual")))
    r.record("copy", o.responds(to: Selector("copy")))
    r.record("copyWithZone", o.responds(to: Selector("copyWithZone:")))
    r.record("noSuchMethod", o.responds(to: Selector("noSuchMethod")))
    r.record("nil_selector", o.responds(to: nil))
}
