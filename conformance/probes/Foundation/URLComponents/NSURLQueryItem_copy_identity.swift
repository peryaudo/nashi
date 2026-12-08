// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_copy_identity(_ r: Recorder) {
    let item = NSURLQueryItem(name: "n", value: "v")
    let copied = item.copy(with: nil) as AnyObject
    r.record("sameObject", copied === item)
    withExtendedLifetime(item) {}
    withExtendedLifetime(copied) {}
}
