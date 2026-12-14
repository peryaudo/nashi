// SPDX-License-Identifier: Apache-2.0
// U47: the documented iOS raw-value mapping.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_NSFileManagerUploadLocalVersionConflictPolicy_raw_values(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let values: [(String, NSFileManagerUploadLocalVersionConflictPolicy)] = [
            ("conflictPolicyDefault", .conflictPolicyDefault),
            ("conflictPolicyFailOnConflict", .conflictPolicyFailOnConflict),
        ]
        for (name, value) in values {
            r.record(name, value.rawValue)
        }

        let maxRawValue = values.map { pair in pair.1.rawValue }.max()!
        let lowRawValue: Int = -1
        r.record("lowInputResult", NSFileManagerUploadLocalVersionConflictPolicy(rawValue: lowRawValue)?.rawValue)
        r.record("aboveMaximumResult", NSFileManagerUploadLocalVersionConflictPolicy(rawValue: maxRawValue + 1)?.rawValue)
    }
}
