// SPDX-License-Identifier: Apache-2.0
// Y6: NSObject does not respond to the zone selectors.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_y6_zone_selectors(_ r: Recorder) {
    r.record("copyWithZone", NSObject().responds(to: Selector("copyWithZone:")))
    r.record("mutableCopyWithZone", NSObject().responds(to: Selector("mutableCopyWithZone:")))
    r.record("class_copyWithZone", NSObject.instancesRespond(to: Selector("copyWithZone:")))
    r.record("class_mutableCopyWithZone", NSObject.instancesRespond(to: Selector("mutableCopyWithZone:")))
}
