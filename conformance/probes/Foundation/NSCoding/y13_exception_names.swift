// SPDX-License-Identifier: Apache-2.0
// Y13: raw values of two exception names.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y13_exception_names(_ r: Recorder) {
    r.record("invalid_argument", NSExceptionName.invalidArgumentException.rawValue)
    r.record("range", NSExceptionName.rangeException.rawValue)
}
