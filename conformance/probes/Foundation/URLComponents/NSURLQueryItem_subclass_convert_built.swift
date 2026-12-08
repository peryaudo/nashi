// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_convert_built(_ r: Recorder) {
    final class Sub: NSURLQueryItem {}
    let s = Sub(name: "n", value: "v")
    r.record("built", true)
    r.record("isNSURLQueryItem", (s as NSURLQueryItem) === s)
    withExtendedLifetime(s) {}
}
