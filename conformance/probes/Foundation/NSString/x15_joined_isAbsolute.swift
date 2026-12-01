// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x15_joined_isAbsolute(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("absolute", ns(NSString.path(withComponents: ["/", "a"])).isAbsolutePath)
    r.record("relative", ns(NSString.path(withComponents: ["a", "b"])).isAbsolutePath)
}
