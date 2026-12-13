// SPDX-License-Identifier: Apache-2.0
// U5: init(name:data:) with an unknown name.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_nstz_name_data_unknown(_ r: Recorder) {
    r.record("unknownWithData", NSTimeZone(name: "Mars/Olympus", data: Data([1, 2, 3]))?.name)
    r.record("unknownWithoutData", NSTimeZone(name: "Mars/Olympus", data: nil)?.name)
    r.record("empty", NSTimeZone(name: "", data: nil)?.name)
}
