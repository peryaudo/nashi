// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_class_name(_ r: Recorder) {
    let c = NSURLComponents()
    r.record("className", NSStringFromClass(type(of: c)))
    r.record("isExactlyNSURLComponents", type(of: c) == NSURLComponents.self)
}
