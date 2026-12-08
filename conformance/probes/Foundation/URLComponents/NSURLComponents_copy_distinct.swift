// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_copy_distinct(_ r: Recorder) {
    let c = NSURLComponents()
    let copied = c.copy(with: nil) as AnyObject
    r.record("sameObject", copied === c)
    withExtendedLifetime(c) {}
    withExtendedLifetime(copied) {}
}
