// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_designated_init_type(_ r: Recorder) {
    final class Sub: NSURLQueryItem {
        let tag: Int
        init(tag: Int) {
            self.tag = tag
            super.init(name: "dn", value: "dv")
        }
        required init?(coder: NSCoder) { fatalError("unused") }
    }
    let s = Sub(tag: 7)
    r.record("isExactlySub", type(of: s) == Sub.self)
    r.record("isNSURLQueryItem", (s as AnyObject) is NSURLQueryItem)
    withExtendedLifetime(s) {}
}
