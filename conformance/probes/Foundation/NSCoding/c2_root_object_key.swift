// SPDX-License-Identifier: Apache-2.0
// C2: the value of NSKeyedArchiveRootObjectKey.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_c2_root_object_key(_ r: Recorder) {
    r.record("root_object_key", NSKeyedArchiveRootObjectKey)
}
