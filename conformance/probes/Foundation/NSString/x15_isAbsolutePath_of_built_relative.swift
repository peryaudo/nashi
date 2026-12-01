// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x15_isAbsolutePath_of_built_relative(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("isAbsolutePath", ns(NSString.path(withComponents: ["a", "b"])).isAbsolutePath)
}
