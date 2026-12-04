// SPDX-License-Identifier: Apache-2.0
// C2: NSExceptionName(rawValue:) of the raw value of each keyed-archiving exception name equals
// that name.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_c2_exception_name_rawvalue(_ r: Recorder) {
    let archive = NSExceptionName.invalidArchiveOperationException
    let unarchive = NSExceptionName.invalidUnarchiveOperationException
    r.record("archive_round_trip", NSExceptionName(rawValue: archive.rawValue) == archive)
    r.record("unarchive_round_trip", NSExceptionName(rawValue: unarchive.rawValue) == unarchive)
}
