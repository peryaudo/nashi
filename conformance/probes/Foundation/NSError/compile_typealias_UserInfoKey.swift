// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_typealias_UserInfoKey(_ r: Recorder) {
    let type: NSString.Type = NSError.UserInfoKey.self
    _ = type
    r.record("compiled", true)
}
