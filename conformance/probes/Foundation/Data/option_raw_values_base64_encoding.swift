// SPDX-License-Identifier: Apache-2.0
// Unspecified (N9): the raw values of the Base-64 encoding options, recorded whole.
import Foundation
import ProbeKit

func probe_Foundation_Data_option_raw_values_base64_encoding(_ r: Recorder) {
    r.record("lineLength64Characters", Int(Data.Base64EncodingOptions.lineLength64Characters.rawValue))
    r.record("lineLength76Characters", Int(Data.Base64EncodingOptions.lineLength76Characters.rawValue))
    r.record("endLineWithCarriageReturn", Int(Data.Base64EncodingOptions.endLineWithCarriageReturn.rawValue))
    r.record("endLineWithLineFeed", Int(Data.Base64EncodingOptions.endLineWithLineFeed.rawValue))
}
