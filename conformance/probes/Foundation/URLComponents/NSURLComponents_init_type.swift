// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_init_type(_ r: Recorder) {
    let c = NSURLComponents()
    r.record("isNSURLComponents", type(of: c) == NSURLComponents.self)
}
