// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_init_rawValue_all_bits(_ r: Recorder) {
    let options = ISO8601DateFormatter.Options(rawValue: UInt.max)
    r.record("rawValueKept", options.rawValue == UInt.max)
    r.record("containsInternetDateTime", options.contains(.withInternetDateTime))
    r.record("containsFractionalSeconds", options.contains(.withFractionalSeconds))
}
