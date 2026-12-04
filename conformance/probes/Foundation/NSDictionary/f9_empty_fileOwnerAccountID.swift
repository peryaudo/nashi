// SPDX-License-Identifier: Apache-2.0
// F9: fileOwnerAccountID() of an empty dictionary.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_f9_empty_fileOwnerAccountID(_ r: Recorder) {
    let d = NSDictionary()
    r.record("answer", d.fileOwnerAccountID()?.intValue)
}
