// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_type(_ r: Recorder) {
    let type: JSONDecoder.Type = JSONDecoder.self
    let object: AnyObject.Type = type
    _ = object
    r.record("compiled", true)
}
