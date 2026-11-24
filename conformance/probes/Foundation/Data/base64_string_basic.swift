// SPDX-License-Identifier: Apache-2.0
// base64EncodedString() of five bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_basic(_ r: Recorder) {
    r.record("string", Data("hello".utf8).base64EncodedString())
}
