// SPDX-License-Identifier: Apache-2.0
// Delegate: optional methods of a delegate that implements none are absent.
import Foundation
import ProbeKit

private final class Silent_d1_call_through_silent_delegate: NSObject, NSUserActivityDelegate {}

func probe_Foundation_NSUserActivity_d1_call_through_silent_delegate(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let d = Silent_d1_call_through_silent_delegate()
    a.delegate = d
    r.record("will_save_present", a.delegate?.userActivityWillSave != nil)
    r.record("was_continued_present", a.delegate?.userActivityWasContinued != nil)
    r.record("did_receive_present", a.delegate?.userActivity(_:didReceive:outputStream:) != nil)
}
