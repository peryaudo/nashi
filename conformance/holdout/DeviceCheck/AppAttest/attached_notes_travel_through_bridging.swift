// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

@MainActor
func probe_DeviceCheck_AppAttest_attached_notes_travel_through_bridging(_ r: Recorder) {
    let error = DCError(.serverUnavailable, userInfo: ["attempt": 3, "where": "upload"])
    r.record("errorCode", error.errorCode)
    r.record("userInfoKeys", error.userInfo.keys.sorted())
    let bridged = error as NSError
    r.record("domain", bridged.domain)
    r.record("bridgedCode", bridged.code)
    r.record("bridgedUserInfoKeys", bridged.userInfo.keys.sorted())
    r.record("attempt", bridged.userInfo["attempt"] as? Int)
    let back = (bridged as any Error) as? DCError
    r.record("backCode", back?.code.rawValue)
    r.record("backEqual", back.map { $0 == error })
}
