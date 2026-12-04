// SPDX-License-Identifier: Apache-2.0
// C2: whether the two keyed-archiving exception names differ from each other and from
// invalidArgumentException and rangeException.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_c2_exception_names_differ(_ r: Recorder) {
    let archive = NSExceptionName.invalidArchiveOperationException
    let unarchive = NSExceptionName.invalidUnarchiveOperationException
    r.record("archive_vs_unarchive", archive == unarchive)
    r.record("archive_vs_invalid_argument", archive == .invalidArgumentException)
    r.record("unarchive_vs_range", unarchive == .rangeException)
}
