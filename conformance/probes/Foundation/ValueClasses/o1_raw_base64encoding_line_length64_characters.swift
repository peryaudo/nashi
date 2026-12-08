// SPDX-License-Identifier: Apache-2.0
// O1: the raw value of NSData.Base64EncodingOptions.lineLength64Characters.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o1_raw_base64encoding_line_length64_characters(_ r: Recorder) {
    r.record("raw", Int(NSData.Base64EncodingOptions.lineLength64Characters.rawValue))
}
