// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_init_class_name(_ r: Recorder) {
    let item = NSURLQueryItem(name: "a", value: "b")
    r.record("className", NSStringFromClass(type(of: item)))
    r.record("isExactlyNSURLQueryItem", type(of: item) == NSURLQueryItem.self)
}
