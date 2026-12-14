// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_explicit_coding_present_other(_ r: Recorder) {
    let original = NSSortDescriptor(key: "age", ascending: false)
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    original.encode(with: archiver)
    archiver.finishEncoding()
    do {
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
        unarchiver.requiresSecureCoding = false
        let decoded = NSSortDescriptor(coder: unarchiver)
        unarchiver.finishDecoding()
        r.record("decoded", decoded != nil)
        r.record("key", decoded?.key)
        r.record("ascending", decoded?.ascending)
    } catch let error as NSError {
        r.record("error_domain", error.domain)
        r.record("error_code", error.code)
    }
}
