// SPDX-License-Identifier: Apache-2.0
// A probe isolated to the main actor, as one that touches UIKit has to be.
import ProbeKit

@MainActor
final class ProbeKitFixtureMainActorState {
    var value = "main actor"
}

@MainActor
func probe_ProbeKitFixture_Table_main_actor(_ r: Recorder) {
    r.record("state", ProbeKitFixtureMainActorState().value)
}
