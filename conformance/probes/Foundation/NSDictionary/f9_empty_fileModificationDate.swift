// SPDX-License-Identifier: Apache-2.0
// F9: fileModificationDate() of an empty dictionary.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_f9_empty_fileModificationDate(_ r: Recorder) {
    let d = NSDictionary()
    r.record("answer", d.fileModificationDate()?.timeIntervalSinceReferenceDate)
}
