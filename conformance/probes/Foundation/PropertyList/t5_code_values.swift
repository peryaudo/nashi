// SPDX-License-Identifier: Apache-2.0
// T5: the values of the five error-code constants.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t5_code_values(_ r: Recorder) {
    r.record("read_corrupt", NSPropertyListReadCorruptError)
    r.record("read_unknown_version", NSPropertyListReadUnknownVersionError)
    r.record("read_stream", NSPropertyListReadStreamError)
    r.record("write_stream", NSPropertyListWriteStreamError)
    r.record("write_invalid", NSPropertyListWriteInvalidError)
}
