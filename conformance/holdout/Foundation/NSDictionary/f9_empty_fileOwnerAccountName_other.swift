// SPDX-License-Identifier: Apache-2.0
// F9: fileOwnerAccountName() of a dictionary that holds only an unrelated key.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_f9_empty_fileOwnerAccountName_other(_ r: Recorder) {
    let d = NSDictionary(objects: [num(1)], forKeys: [str("unrelated")])
    r.record("answer", d.fileOwnerAccountName())
}
