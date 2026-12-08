// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_inherited_init_convert(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    r.record("built", true)
    let v = s as NSURLComponents as URLComponents
    r.record("converted", true)
    withExtendedLifetime((s, v)) {}
}
