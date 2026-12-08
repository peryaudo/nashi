// SPDX-License-Identifier: Apache-2.0
// O1: the raw value of NSData.Base64DecodingOptions.ignoreUnknownCharacters.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o1_raw_base64decoding_ignore_unknown_characters(_ r: Recorder) {
    r.record("raw", Int(NSData.Base64DecodingOptions.ignoreUnknownCharacters.rawValue))
}
