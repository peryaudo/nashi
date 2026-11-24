// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_decode(_ r: Recorder) {
    let decoder = JSONDecoder()
    let decode: (Int.Type, Data) throws -> Int = decoder.decode(_:from:)
    _ = decode
    r.record("compiled", true)
}
