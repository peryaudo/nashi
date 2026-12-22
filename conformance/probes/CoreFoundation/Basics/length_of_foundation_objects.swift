// SPDX-License-Identifier: Apache-2.0
// The length of NSData and NSMutableData passed as CFData.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_length_of_foundation_objects(_ r: Recorder) {
    r.record("data", CFDataGetLength(NSData(data: Data([1, 2, 3])) as CFData))
    r.record("mutable_zeroed", CFDataGetLength(NSMutableData(length: 20)! as CFData))
    r.record("mutable_capacity_only", CFDataGetLength(NSMutableData(capacity: 64)! as CFData))
}
