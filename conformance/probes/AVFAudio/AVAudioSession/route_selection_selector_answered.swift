// SPDX-License-Identifier: Apache-2.0
// One step short of preparing a route selection, which ended the process.
import AVFAudio
import AVKit
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_route_selection_selector_answered(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    r.record("completion_handler", s.responds(to: NSSelectorFromString("prepareRouteSelectionForPlaybackWithCompletionHandler:")))
}
