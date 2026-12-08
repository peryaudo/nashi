// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_copy_type(_ r: Recorder) {
    let c = NSURLComponents()
    let copied = c.copy(with: nil)
    r.record("isNSURLComponents", copied is NSURLComponents)
}
