// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

@MainActor
func probe_DeviceCheck_AppAttest_shared_objects_identity(_ r: Recorder) {
    let firstService = DCAppAttestService.shared
    let secondService = DCAppAttestService.shared
    r.record("serviceIdentical", firstService === secondService)
    let firstDevice = DCDevice.current
    let secondDevice = DCDevice.current
    r.record("deviceIdentical", firstDevice === secondDevice)
}
