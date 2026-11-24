// SPDX-License-Identifier: Apache-2.0
// The two last characters of the alphabet.
import Foundation
import ProbeKit

func probe_Foundation_Data_base64_string_plus_and_slash(_ r: Recorder) {
    r.record("string", Data([0xFB, 0xFF, 0xBF]).base64EncodedString())
}
