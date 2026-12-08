// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_inherited_init_type(_ r: Recorder) {
    final class Sub: NSURLQueryItem {}
    let s = Sub(name: "n", value: "v")
    r.record("isExactlySub", type(of: s) == Sub.self)
    r.record("isNSURLQueryItem", (s as AnyObject) is NSURLQueryItem)
    withExtendedLifetime(s) {}
}
