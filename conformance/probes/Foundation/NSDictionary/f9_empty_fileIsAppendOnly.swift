// SPDX-License-Identifier: Apache-2.0
// F9: fileIsAppendOnly() of an empty dictionary.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_f9_empty_fileIsAppendOnly(_ r: Recorder) {
    let d = NSDictionary()
    r.record("answer", d.fileIsAppendOnly())
}
