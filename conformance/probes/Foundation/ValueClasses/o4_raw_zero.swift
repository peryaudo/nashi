// SPDX-License-Identifier: Apache-2.0
// O4: init(rawValue: 0) of each option set: empty.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o4_raw_zero(_ r: Recorder) {
    r.record("reading", NSData.ReadingOptions(rawValue: 0).isEmpty)
    r.record("writing", NSData.WritingOptions(rawValue: 0).isEmpty)
    r.record("search", NSData.SearchOptions(rawValue: 0).isEmpty)
    r.record("encoding", NSData.Base64EncodingOptions(rawValue: 0).isEmpty)
    r.record("decoding", NSData.Base64DecodingOptions(rawValue: 0).isEmpty)
}
