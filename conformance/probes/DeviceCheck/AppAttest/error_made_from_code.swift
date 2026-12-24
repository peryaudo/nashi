// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

@MainActor
func probe_DeviceCheck_AppAttest_error_made_from_code(_ r: Recorder) {
    let error = DCError(.featureUnsupported)
    r.record("code", error.code.rawValue)
    r.record("errorCode", error.errorCode)
    r.record("userInfoKeys", error.userInfo.keys.sorted())
    r.record("equalSame", error == DCError(.featureUnsupported))
    r.record("equalOther", error == DCError(.invalidKey))
    let bridged = error as NSError
    r.record("domain", bridged.domain)
    r.record("bridgedCode", bridged.code)
    r.record("bridgedUserInfoKeys", bridged.userInfo.keys.sorted())
    let noted = DCError(.invalidInput, userInfo: ["note": "first"])
    r.record("notedKeys", noted.userInfo.keys.sorted())
    r.record("notedValue", noted.userInfo["note"] as? String)
    r.record("notedBridgedValue", (noted as NSError).userInfo["note"] as? String)
    r.record("notedEqualPlain", noted == DCError(.invalidInput))
    r.record("plainErrorUserInfoKeys", error.errorUserInfo.keys.sorted())
    r.record("notedErrorUserInfoKeys", noted.errorUserInfo.keys.sorted())
    r.record("notedErrorUserInfoValue", noted.errorUserInfo["note"] as? String)
}
