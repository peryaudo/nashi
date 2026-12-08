// SPDX-License-Identifier: Apache-2.0
// Unspecified (N9): the raw value of the Base-64 decoding option.
import Foundation
import ProbeKit

func probe_Foundation_Data_option_raw_values_base64_decoding(_ r: Recorder) {
    r.record("ignoreUnknownCharacters", Int(Data.Base64DecodingOptions.ignoreUnknownCharacters.rawValue))
}
