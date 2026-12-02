// SPDX-License-Identifier: Apache-2.0
// D41: RunLoop takes equality, hashing, and its descriptions from NSObject: relations between them,
// recorded as Booleans because the strings hold addresses.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_d41_runloop_object_protocols(_ r: Recorder) {
    let loop = RunLoop.current
    let main = RunLoop.main
    r.record("isEqual_self", loop.isEqual(loop))
    r.record("hash_matches_hashValue", loop.hash == loop.hashValue)
    r.record("set_of_same_twice", Set([loop, RunLoop.current]).count)
    r.record("main_equals_main", main == RunLoop.main)
    r.record("describing_is_description", String(describing: loop) == loop.description)
    r.record("reflecting_is_debugDescription", String(reflecting: loop) == loop.debugDescription)
    r.record("format_object_is_description", String(format: "%@", loop) == loop.description)
    r.record("description_empty", loop.description.isEmpty)
}
