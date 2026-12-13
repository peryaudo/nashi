// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit


func probe_Foundation_URLComponents_NSURLComponents_subclass_convert_designated(_ r: Recorder) {
    final class Sub: NSURLComponents {
        let tag: Int
        init(tag: Int) {
            self.tag = tag
            super.init()
        }
    }
    let s = Sub(tag: 7)
    let v = s as NSURLComponents as URLComponents
    r.record("string", v.string)
    r.record("tag", s.tag)
    withExtendedLifetime(s) {}
}
