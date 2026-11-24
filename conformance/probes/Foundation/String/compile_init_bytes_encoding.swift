// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_init_bytes_encoding(_ r: Recorder) {
    let fromArray: ([UInt8], String.Encoding) -> String? = String.init(bytes:encoding:)
    let fromData: (Data, String.Encoding) -> String? = String.init(bytes:encoding:)
    _ = (fromArray, fromData)

    r.record("compiled", true)
}
