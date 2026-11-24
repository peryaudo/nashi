// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the length from which the children change, tried at 63 and at 64 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_mirror_children_labels_64(_ r: Recorder) {
    r.record("labels63", Mirror(reflecting: Data(count: 63)).children.map { $0.label ?? "<none>" })
    r.record("labels64", Mirror(reflecting: Data(count: 64)).children.map { $0.label ?? "<none>" })
}
