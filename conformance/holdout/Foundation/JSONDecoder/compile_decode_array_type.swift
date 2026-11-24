// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_decode_array_type(_ r: Recorder) {
    let decoder = JSONDecoder()
    let decode: ([String: [Double]].Type, Data) throws -> [String: [Double]] = decoder.decode(_:from:)
    _ = decode
    r.record("compiled", true)
}
