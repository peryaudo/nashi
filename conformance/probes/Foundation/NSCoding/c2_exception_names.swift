// SPDX-License-Identifier: Apache-2.0
// C2: rawValue of the two keyed-archiving exception names.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_c2_exception_names(_ r: Recorder) {
    r.record("invalid_archive_operation", NSExceptionName.invalidArchiveOperationException.rawValue)
    r.record("invalid_unarchive_operation", NSExceptionName.invalidUnarchiveOperationException.rawValue)
}
