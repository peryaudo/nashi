// SPDX-License-Identifier: Apache-2.0
// Unspecified (N10): the names of the five option sets as text.
import Foundation
import ProbeKit

func probe_Foundation_Data_type_name_option_sets(_ r: Recorder) {
    r.record("reading", String(reflecting: Data.ReadingOptions.self))
    r.record("writing", String(reflecting: Data.WritingOptions.self))
    r.record("base64Encoding", String(reflecting: Data.Base64EncodingOptions.self))
    r.record("base64Decoding", String(reflecting: Data.Base64DecodingOptions.self))
    r.record("search", String(reflecting: Data.SearchOptions.self))
}
