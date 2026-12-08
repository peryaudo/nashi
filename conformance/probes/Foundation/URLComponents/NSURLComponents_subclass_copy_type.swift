// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_subclass_copy_type(_ r: Recorder) {
    final class Sub: NSURLComponents {}
    let s = Sub()
    let copied = s.copy(with: nil) as AnyObject
    r.record("copyIsSub", copied is Sub)
    r.record("copyIsNSURLComponents", copied is NSURLComponents)
    r.record("copyIsReceiver", copied === s)
    withExtendedLifetime((s, copied)) {}
}
