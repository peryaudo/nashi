// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit


func probe_Foundation_URLComponents_NSURLComponents_subclass_convert_inherited(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let v = s as NSURLComponents as URLComponents
    r.record("string", v.string)
    r.record("equalsEmpty", v == URLComponents())
    withExtendedLifetime(s) {}
}
