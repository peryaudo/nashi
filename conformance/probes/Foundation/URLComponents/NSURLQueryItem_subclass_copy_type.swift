// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_copy_type(_ r: Recorder) {
    final class Sub: NSURLQueryItem {}
    let s = Sub(name: "n", value: "v")
    let copied = s.copy(with: nil) as AnyObject
    r.record("copyIsSub", copied is Sub)
    r.record("copyIsNSURLQueryItem", copied is NSURLQueryItem)
    r.record("copyIsReceiver", copied === s)
    withExtendedLifetime((s, copied)) {}
}
