// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_designated_init_convert(_ r: Recorder) {
    final class Sub: NSURLComponents {
        let tag: Int
        init(tag: Int) {
            self.tag = tag
            super.init()
        }
    }
    let s = Sub(tag: 7)
    r.record("built", true)
    let v = s as NSURLComponents as URLComponents
    r.record("converted", true)
    withExtendedLifetime((s, v)) {}
}
