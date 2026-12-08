// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_copies_distinct_from_each_other(_ r: Recorder) {
    let c = NSURLComponents()
    let first = c.copy(with: nil) as AnyObject
    let second = c.copy(with: nil) as AnyObject
    r.record("firstIsNSURLComponents", first is NSURLComponents)
    r.record("sameObject", first === second)
    withExtendedLifetime(c) {}
    withExtendedLifetime(first) {}
    withExtendedLifetime(second) {}
}
