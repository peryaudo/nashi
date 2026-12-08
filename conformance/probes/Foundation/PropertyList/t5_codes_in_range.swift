// SPDX-License-Identifier: Apache-2.0
// T5: whether each of the five codes lies between the minimum and the maximum.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t5_codes_in_range(_ r: Recorder) {
    func inside(_ c: Int) -> Bool { NSPropertyListErrorMinimum <= c && c <= NSPropertyListErrorMaximum }
    r.record("read_corrupt", inside(NSPropertyListReadCorruptError))
    r.record("read_unknown_version", inside(NSPropertyListReadUnknownVersionError))
    r.record("read_stream", inside(NSPropertyListReadStreamError))
    r.record("write_stream", inside(NSPropertyListWriteStreamError))
    r.record("write_invalid", inside(NSPropertyListWriteInvalidError))
}
