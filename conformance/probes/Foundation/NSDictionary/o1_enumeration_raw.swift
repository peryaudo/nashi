// SPDX-License-Identifier: Apache-2.0
// O1: the rawValue of NSEnumerationOptions.concurrent and .reverse.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_o1_enumeration_raw(_ r: Recorder) {
    r.record("concurrent", NSEnumerationOptions.concurrent.rawValue)
    r.record("reverse", NSEnumerationOptions.reverse.rawValue)
}
