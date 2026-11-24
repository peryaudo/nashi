// SPDX-License-Identifier: Apache-2.0
// base64EncodedData() gives the same characters as bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_data_basic(_ r: Recorder) {
    let out = Data("hello".utf8).base64EncodedData()
    r.record("bytes", Array(out))
    r.record("text", String(data: out, encoding: .utf8))
}
