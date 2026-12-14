// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_type_URLError_Code(_ r: Recorder) {
    let _: URLError.Code.Type = URLError.Code.self
    r.record("compiled", true)
}
