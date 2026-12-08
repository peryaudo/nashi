// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_upcast(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let u = s as NSURLComponents
    r.record("sameObject", u === s)
    r.record("upcastIsSub", (u as AnyObject) is Sub)
    withExtendedLifetime((s, u)) {}
}
