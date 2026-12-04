// SPDX-License-Identifier: Apache-2.0
// C2: as the public probe c2_exception_name_rawvalue, through NSExceptionName(_:) and a Set of the
// two names.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_c2_exception_name_rawvalue_other(_ r: Recorder) {
    let names: Set<NSExceptionName> = [NSExceptionName(NSExceptionName.invalidArchiveOperationException.rawValue), NSExceptionName(NSExceptionName.invalidUnarchiveOperationException.rawValue)]
    r.record("count", names.count)
    r.record("has_archive", names.contains(.invalidArchiveOperationException))
    r.record("has_unarchive", names.contains(.invalidUnarchiveOperationException))
}
