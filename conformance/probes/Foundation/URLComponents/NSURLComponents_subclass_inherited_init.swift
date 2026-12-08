// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_inherited_init(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    r.record("isExactlySub", type(of: s) == Sub.self)
    r.record("isNSURLComponents", (s as AnyObject) is NSURLComponents)
    let v = s as NSURLComponents as URLComponents
    r.record("string", v.string)
    withExtendedLifetime(s) {}
}
